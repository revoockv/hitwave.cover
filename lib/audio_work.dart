import 'package:revoockv_audio_enhance/revoockv_audio_enhance.dart' show AudioProgress;

import 'core/data/data_sources/take_audio_codec.dart';
import 'core/data/models/audio_job.dart';
import 'core/data/models/audio_work_request_model.dart';
import 'core/data/models/audio_work_result_model.dart';
import 'features/recordings/data/data_sources/take_to_mono.dart';
import 'features/recordings/data/data_sources/wav_to_mp3.dart';
import 'features/vocal_enhance/data/data_sources/vocal_enhance_work.dart';
import 'features/vocal_enhance/data/models/enhance_request_model.dart';
import 'features/vocal_enhance/data/models/enhanced_take_model.dart';

/// Does a [request] of the web version, in the audio worker or — without one — in the page; [report] gets the progress
/// as JSON text.
///
/// Like everything it calls, this file imports nothing of Flutter and no `dart:io`: the worker is compiled without them.
AudioWorkResultModel runAudioWork(AudioWorkRequestModel request, void Function(String progress) report) {
  switch (request.job) {
    case AudioJob.take:
      return AudioWorkResultModel(file: TakeToMono.finish(request.file));
    case AudioJob.flac:
      return AudioWorkResultModel(file: TakeAudioCodec.flacOf(request.file));
    case AudioJob.mp3:
      return AudioWorkResultModel(file: WavToMp3.convert(request.file));
    case AudioJob.analyze:
      return AudioWorkResultModel(report: VocalEnhanceWork.analyze(request.file, path: request.job.name).toJsonText());
    case AudioJob.enhance:
      final EnhanceRequestModel arguments = EnhanceRequestModel.fromJsonText(request.arguments);
      final EnhancedTakeModel take = VocalEnhanceWork.enhance(
        request.file,
        inputPath: arguments.inputPath,
        outputPath: arguments.outputPath,
        preset: arguments.preset,
        settings: arguments.settings,
        onProgress: (AudioProgress progress) => report(VocalEnhanceWork.progressModel(progress).toJsonText()),
      );
      return AudioWorkResultModel(file: take.file, report: take.report.toJsonText());
  }
}
