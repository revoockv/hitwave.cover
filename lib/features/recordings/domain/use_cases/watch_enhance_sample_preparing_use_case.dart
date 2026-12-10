import 'package:flutter/foundation.dart' show ValueListenable;

import '../repositories/enhance_sample_repository.dart';

/// Use case that tells whether the test clip is being enhanced.
final class WatchEnhanceSamplePreparingUseCase {
  final EnhanceSampleRepository _repository;

  /// Creates a [WatchEnhanceSamplePreparingUseCase].
  WatchEnhanceSamplePreparingUseCase(this._repository);

  /// Returns the state; the same instance on every call.
  ValueListenable<bool> call() {
    return _repository.watchPreparing();
  }
}
