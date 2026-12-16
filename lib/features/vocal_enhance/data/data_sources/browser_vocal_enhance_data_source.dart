import 'dart:typed_data';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/models/audio_job.dart';
import '../../../../core/data/models/audio_work_request_model.dart';
import '../../../../core/data/models/audio_work_result_model.dart';
import '../models/enhance_progress_model.dart';
import '../models/enhance_report_model.dart';
import '../models/enhance_request_model.dart';
import '../models/recording_analysis_model.dart';
import 'vocal_enhance_data_source.dart';
import 'vocal_enhance_work.dart';

/// [VocalEnhanceDataSource] of the web version: the engine runs in the audio worker on the files kept by the browser.
final class BrowserVocalEnhanceDataSource implements VocalEnhanceDataSource {
  final AppFilesDataSource _files;
  final AudioWorkerDataSource _worker;

  /// Creates a [BrowserVocalEnhanceDataSource].
  BrowserVocalEnhanceDataSource({required this._files, required this._worker});

  @override
  Map<String, double> presetValues(String preset) => VocalEnhanceWork.presetValues(preset);

  @override
  Future<RecordingAnalysisModel> analyze(String inputPath) => _engine(() async {
    final AudioWorkResultModel result = await _worker.run(
      AudioWorkRequestModel(job: AudioJob.analyze, file: await _files.read(inputPath)),
    );
    return RecordingAnalysisModel.fromJsonText(result.report);
  });

  @override
  Future<EnhanceReportModel> enhance({
    required String inputPath,
    required String outputPath,
    required String preset,
    required Map<String, double> settings,
    required void Function(EnhanceProgressModel progress) onProgress,
  }) => _engine(() async {
    final Uint8List take = await _files.read(inputPath);
    final EnhanceRequestModel request = EnhanceRequestModel(
      inputPath: inputPath,
      outputPath: outputPath,
      preset: preset,
      settings: settings,
    );
    final AudioWorkResultModel result = await _worker.run(
      AudioWorkRequestModel(job: AudioJob.enhance, file: take, arguments: request.toJsonText()),
      onProgress: (String progress) => onProgress(EnhanceProgressModel.fromJsonText(progress)),
    );
    await _files.write(outputPath, result.file!);
    return EnhanceReportModel.fromJsonText(result.report);
  });

  /// Runs [work]; anything going wrong becomes a [VocalEnhanceEngineException].
  static Future<T> _engine<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on VocalEnhanceEngineException {
      rethrow;
    } on Object catch (e) {
      throw VocalEnhanceEngineException(e.toString());
    }
  }
}
