import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/audio_work.dart';
import 'package:hitwave.cover/core/data/models/audio_job.dart';
import 'package:hitwave.cover/core/data/models/audio_work_request_model.dart';
import 'package:hitwave.cover/core/data/models/audio_work_result_model.dart';
import 'package:hitwave.cover/features/recordings/data/models/wav_pcm_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/enhance_progress_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/enhance_report_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/enhance_request_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/recording_analysis_model.dart';

/// A 16-bit stereo WAV at 48 kHz: quiet noise, then a tone, the same in both channels.
Uint8List stereoTake({int seconds = 4}) {
  const int rate = 48000;
  final Random random = Random(1);
  final int frames = rate * seconds;
  final ByteData data = ByteData(44 + frames * 4);
  void id(int at, String text) => text.codeUnits.asMap().forEach((int i, int c) => data.setUint8(at + i, c));
  id(0, 'RIFF');
  data.setUint32(4, 36 + frames * 4, Endian.little);
  id(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 2, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 4, Endian.little);
  data.setUint16(32, 4, Endian.little);
  data.setUint16(34, 16, Endian.little);
  id(36, 'data');
  data.setUint32(40, frames * 4, Endian.little);
  for (int i = 0; i < frames; i++) {
    final double tone = i < rate ? 0 : 0.2 * sin(2 * pi * 220 * i / rate);
    final int sample = ((tone + (random.nextDouble() - 0.5) * 0.01) * 32767).round();
    data.setInt16(44 + i * 4, sample, Endian.little);
    data.setInt16(46 + i * 4, sample, Endian.little);
  }
  return data.buffer.asUint8List();
}

void main() {
  // What the audio worker of the web version does, without the worker around it.
  test('a take becomes mono, is measured, enhanced and made an MP3', () {
    final Uint8List take = stereoTake();
    void ignore(String _) {}

    final Uint8List mono = runAudioWork(AudioWorkRequestModel(job: AudioJob.mono, wav: take), ignore).file!;
    expect(WavPcmModel.fromBytes(mono).channels, hasLength(1));
    expect(runAudioWork(AudioWorkRequestModel(job: AudioJob.mono, wav: mono), ignore).file, isNull);

    final RecordingAnalysisModel analysis = RecordingAnalysisModel.fromJsonText(
      runAudioWork(AudioWorkRequestModel(job: AudioJob.analyze, wav: mono), ignore).report,
    );
    expect(analysis.durationSeconds, closeTo(4, 0.01));

    final List<EnhanceProgressModel> steps = <EnhanceProgressModel>[];
    final AudioWorkResultModel enhanced = runAudioWork(
      AudioWorkRequestModel(
        job: AudioJob.enhance,
        wav: mono,
        arguments: const EnhanceRequestModel(
          inputPath: 'recordings/a_raw.wav',
          outputPath: 'recordings/a_enhanced.wav',
          preset: 'studio',
          settings: <String, double>{'trim_silence': 1},
        ).toJsonText(),
      ),
      (String progress) => steps.add(EnhanceProgressModel.fromJsonText(progress)),
    );
    final EnhanceReportModel report = EnhanceReportModel.fromJsonText(enhanced.report);
    expect(steps, isNotEmpty);
    expect(report.outputPath, 'recordings/a_enhanced.wav');
    expect(report.settings['trim_silence'], 1);
    expect(report.keptFromSeconds, greaterThan(0));
    expect(WavPcmModel.fromBytes(enhanced.file!).channels, hasLength(2));

    final Uint8List mp3 = runAudioWork(AudioWorkRequestModel(job: AudioJob.mp3, wav: enhanced.file!), ignore).file!;
    expect(mp3.first, 0xFF);
    expect(mp3.length, lessThan(enhanced.file!.length ~/ 5));
  });
}
