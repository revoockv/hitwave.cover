import 'package:flutter/foundation.dart' show ValueListenable;

import '../entities/enhance_options.dart';
import '../repositories/vocal_enhance_repository.dart';

/// Use case that exposes how takes are enhanced.
final class WatchEnhanceOptionsUseCase {
  final VocalEnhanceRepository _repository;

  /// Creates a [WatchEnhanceOptionsUseCase].
  WatchEnhanceOptionsUseCase(this._repository);

  /// Returns the options; the same instance on every call.
  ValueListenable<EnhanceOptions> call() {
    return _repository.watchOptions();
  }
}
