import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/flac_decoder.dart';
import 'package:hitwave.cover/core/data/models/pcm_samples_model.dart';
import 'package:hitwave.cover/features/recordings/data/data_sources/take_file_service.dart';
import 'package:hitwave.cover/features/recordings/data/models/wav_pcm_model.dart';

/// A 16-bit WAV with one list of integer samples per channel.
Uint8List wav16(List<List<int>> channels, {int rate = 48000}) {
  final int frames = channels.first.length;
  final int count = channels.length;
  final ByteData data = ByteData(44 + frames * count * 2);
  void id(int at, String text) => text.codeUnits.asMap().forEach((int i, int c) => data.setUint8(at + i, c));
  id(0, 'RIFF');
  data.setUint32(4, 36 + frames * count * 2, Endian.little);
  id(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, count, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * count * 2, Endian.little);
  data.setUint16(32, count * 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  id(36, 'data');
  data.setUint32(40, frames * count * 2, Endian.little);
  for (int i = 0; i < frames; i++) {
    for (int c = 0; c < count; c++) {
      data.setInt16(44 + (i * count + c) * 2, channels[c][i], Endian.little);
    }
  }
  return data.buffer.asUint8List();
}

void main() {
  late Directory folder;
  final TakeFileService service = TakeFileService();
  final Random random = Random(5);
  final List<int> voice = <int>[
    for (int i = 0; i < 48000; i++) (8000 * sin(i / 9) + random.nextInt(200) - 100).round(),
  ];

  setUp(() => folder = Directory.systemTemp.createTempSync('take_file'));
  tearDown(() => folder.deleteSync(recursive: true));

  PcmSamplesModel flacAt(String path) => FlacDecoder.decode(File(path).readAsBytesSync());

  test('a recorded take with two equal channels becomes mono FLAC with the same samples', () async {
    final File wav = File('${folder.path}/a_raw.wav')..writeAsBytesSync(wav16(<List<int>>[voice, voice]));
    await service.finishTake(recordedPath: wav.path, flacPath: '${folder.path}/a_raw.flac');
    final PcmSamplesModel mono = flacAt('${folder.path}/a_raw.flac');
    expect(mono.channels.single, voice);
    expect(mono.sampleRate, 48000);
    expect(wav.existsSync(), isTrue, reason: 'the library deletes the WAV once it uses the FLAC');
    expect(File('${folder.path}/a_raw.flac.part').existsSync(), isFalse);
    expect(WavPcmModel.fromBytes(File('${folder.path}/a_raw.flac').readAsBytesSync()).channels, hasLength(1));
  });

  test('a real stereo take stays stereo', () async {
    final List<int> other = <int>[for (int i = 0; i < 48000; i++) (6000 * sin(i / 7)).round()];
    final File wav = File('${folder.path}/b_raw.wav')..writeAsBytesSync(wav16(<List<int>>[voice, other]));
    await service.finishTake(recordedPath: wav.path, flacPath: '${folder.path}/b_raw.flac');
    final PcmSamplesModel stereo = flacAt('${folder.path}/b_raw.flac');
    expect(stereo.channels[0], voice);
    expect(stereo.channels[1], other);
  });

  test('an older WAV take becomes FLAC and goes back to the same WAV for an older device', () async {
    final Uint8List bytes = wav16(<List<int>>[voice]);
    final File wav = File('${folder.path}/c_raw.wav')..writeAsBytesSync(bytes);
    await service.toFlac(wavPath: wav.path, flacPath: '${folder.path}/c_raw.flac');
    await service.toWav(flacPath: '${folder.path}/c_raw.flac', wavPath: '${folder.path}/copy.wav');
    expect(File('${folder.path}/copy.wav').readAsBytesSync(), bytes);
  });

  test('a WAV that FLAC cannot keep exactly fails and nothing is written', () async {
    final Uint8List float = wav16(<List<int>>[voice])..[20] = 3;
    final File wav = File('${folder.path}/d_raw.wav')..writeAsBytesSync(float);
    await expectLater(service.toFlac(wavPath: wav.path, flacPath: '${folder.path}/d_raw.flac'), throwsA(anything));
    expect(File('${folder.path}/d_raw.flac').existsSync(), isFalse);
  });
}
