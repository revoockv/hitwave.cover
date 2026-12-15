import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:revoockv_audio_enhance/revoockv_audio_enhance.dart' as audio;

import '../../../../core/domain/entities/disposable_resource.dart';
import '../models/enhance_progress_model.dart';
import '../models/enhance_report_model.dart';
import '../models/enhanced_take_model.dart';
import '../models/recording_analysis_model.dart';
import 'vocal_enhance_data_source.dart';
import 'vocal_enhance_work.dart';

/// [VocalEnhanceDataSource] on the pure-Dart `revoockv_audio_enhance` package.
///
/// Every request runs in its own background isolate, which reads the take (FLAC or WAV), processes it and
/// writes the result itself, so the audio never crosses into the UI isolate. Settings use the
/// engine's snake_case names (`noise_reduction_db`, `trim_silence`, …).
final class PackageVocalEnhanceDataSource implements VocalEnhanceDataSource, DisposableResource {
  static const String _closedError = 'The audio engine stopped';
  static const String _temporarySuffix = '.part';
  static const String _noFileError = 'no such file: ';

  final Set<audio.AudioTask<Object?>> _running = <audio.AudioTask<Object?>>{};

  /// Creates a [PackageVocalEnhanceDataSource].
  PackageVocalEnhanceDataSource();

  @override
  Future<RecordingAnalysisModel> analyze(String inputPath) =>
      _run(audio.AudioTask<RecordingAnalysisModel>.start(_analyzeWork(inputPath)));

  @override
  Map<String, double> presetValues(String preset) => VocalEnhanceWork.presetValues(preset);

  @override
  Future<EnhanceReportModel> enhance({
    required String inputPath,
    required String outputPath,
    required String preset,
    required Map<String, double> settings,
    required void Function(EnhanceProgressModel progress) onProgress,
  }) async {
    final audio.AudioTask<EnhanceReportModel> task = audio.AudioTask<EnhanceReportModel>.start(
      _enhanceWork(inputPath, outputPath, preset, settings),
    );
    final StreamSubscription<audio.AudioProgress> progress = task.progress.listen(
      (audio.AudioProgress p) => onProgress(VocalEnhanceWork.progressModel(p)),
    );
    try {
      return await _run(task);
    } finally {
      await progress.cancel();
    }
  }

  /// Stops the running requests; they fail with [VocalEnhanceEngineException].
  @override
  void dispose() {
    for (final audio.AudioTask<Object?> task in _running.toList()) {
      task.cancel();
    }
    _running.clear();
  }

  Future<T> _run<T>(audio.AudioTask<T> task) async {
    _running.add(task);
    try {
      return await task.result;
    } on audio.AudioTaskCancelledException {
      throw const VocalEnhanceEngineException(_closedError);
    } on VocalEnhanceEngineException {
      rethrow;
    } catch (e) {
      throw VocalEnhanceEngineException(e.toString());
    } finally {
      _running.remove(task);
    }
  }

  // The work is built in static functions, so the closure sent to the background isolate holds
  // only these values (a closure made inside an instance method could drag along the progress
  // callback and everything it holds).
  static audio.AudioWork<RecordingAnalysisModel> _analyzeWork(String inputPath) =>
      (audio.AudioProgressListener report) => VocalEnhanceWork.analyze(_read(inputPath), path: inputPath);

  static audio.AudioWork<EnhanceReportModel> _enhanceWork(
    String inputPath,
    String outputPath,
    String preset,
    Map<String, double> settings,
  ) =>
      (audio.AudioProgressListener report) => _enhanceFile(inputPath, outputPath, preset, settings, report);

  /// Runs in the background isolate: read, enhance, write atomically, report the levels.
  static EnhanceReportModel _enhanceFile(
    String inputPath,
    String outputPath,
    String preset,
    Map<String, double> settings,
    audio.AudioProgressListener report,
  ) {
    final EnhancedTakeModel take = VocalEnhanceWork.enhance(
      _read(inputPath),
      inputPath: inputPath,
      outputPath: outputPath,
      preset: preset,
      settings: settings,
      onProgress: report,
    );
    final File output = File(outputPath);
    output.parent.createSync(recursive: true);
    final File temporary = File('$outputPath$_temporarySuffix');
    temporary.writeAsBytesSync(take.file, flush: true);
    temporary.renameSync(output.path);
    return take.report;
  }

  static Uint8List _read(String path) {
    final File file = File(path);
    if (!file.existsSync()) {
      throw VocalEnhanceEngineException('$_noFileError$path');
    }
    return file.readAsBytesSync();
  }
}
