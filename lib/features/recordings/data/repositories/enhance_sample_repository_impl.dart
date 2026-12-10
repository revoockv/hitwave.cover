import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../../../core/domain/entities/disposable_resource.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../vocal_enhance/domain/entities/enhance_options.dart';
import '../../../vocal_enhance/domain/entities/enhance_report.dart';
import '../../../vocal_enhance/domain/entities/vocal_enhance_failure.dart';
import '../../../vocal_enhance/domain/repositories/vocal_enhance_repository.dart';
import '../../domain/entities/enhance_sample.dart';
import '../../domain/entities/recordings_failure.dart';
import '../../domain/repositories/enhance_sample_repository.dart';
import '../data_sources/enhance_sample_service.dart';

/// [EnhanceSampleRepository] on the bundled clip and the vocal-enhance engine.
///
/// The enhanced clip is remembered with the options it was made with, so listening again without
/// a change does not enhance it again.
final class EnhanceSampleRepositoryImpl implements EnhanceSampleRepository, DisposableResource {
  static const String _prepareLog = 'PrepareEnhanceSample: ';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';

  final EnhanceSampleService _files;
  final VocalEnhanceRepository _engine;
  final Logger _logger;

  final ValueNotifier<bool> _preparing = ValueNotifier<bool>(false);

  EnhanceSample? _enhanced;
  EnhanceOptions? _enhancedWith;

  /// Creates an [EnhanceSampleRepositoryImpl].
  EnhanceSampleRepositoryImpl({required this._files, required this._engine, required this._logger});

  /// Releases the state.
  @override
  void dispose() {
    _preparing.dispose();
  }

  @override
  ValueListenable<bool> watchPreparing() => _preparing;

  @override
  Future<Result<EnhanceSample, RecordingsFailure>> prepare({required bool enhanced}) async {
    try {
      final String raw = await _files.rawPath();
      if (!enhanced) return Result.success(_enhanced ?? EnhanceSample(rawPath: raw, enhancedPath: null));
      final EnhanceOptions options = _engine.watchOptions().value;
      final EnhanceSample? ready = _enhanced;
      if (ready != null && _sameOptions(_enhancedWith, options)) return Result.success(ready);
      return await _enhance(raw, options);
    } on Exception catch (e) {
      _logger.e('$_prepareLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.enhanceSample);
    }
  }

  Future<Result<EnhanceSample, RecordingsFailure>> _enhance(String raw, EnhanceOptions options) async {
    _preparing.value = true;
    try {
      final Result<EnhanceReport, VocalEnhanceFailure> result = await _engine.enhanceRecording(
        inputPath: raw,
        outputPath: await _files.enhancedPath(),
        preset: options.preset,
        roomToneSeconds: null,
        trimSilence: false,
        settings: options.changes,
      );
      switch (result) {
        case SuccessResult<EnhanceReport, VocalEnhanceFailure>(:final EnhanceReport value):
          final EnhanceSample sample = EnhanceSample(
            rawPath: raw,
            enhancedPath: value.outputPath,
            keptFromSeconds: value.keptFromSeconds,
            keptToSeconds: value.keptToSeconds,
          );
          _enhanced = sample;
          _enhancedWith = options;
          _logger.i('$_prepareLog$_successLog${value.secondsSpent}');
          return Result.success(sample);
        case FailureResult<EnhanceReport, VocalEnhanceFailure>(:final VocalEnhanceFailure failure):
          _logger.e('$_prepareLog$_failureLog${failure.name}');
          return const Result.failure(RecordingsFailure.enhanceSample);
      }
    } finally {
      _preparing.value = false;
    }
  }

  static bool _sameOptions(EnhanceOptions? a, EnhanceOptions b) {
    if (a == null || a.preset != b.preset || a.changes.length != b.changes.length) return false;
    return a.changes.every(b.changes.contains);
  }
}
