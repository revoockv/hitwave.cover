import 'package:flutter/foundation.dart' show ValueListenable;

import '../entities/storage_usage.dart';
import '../repositories/storage_repository.dart';

/// Use case that exposes the space the app takes in the browser.
final class WatchStorageUsageUseCase {
  final StorageRepository _repository;

  /// Creates a [WatchStorageUsageUseCase].
  WatchStorageUsageUseCase(this._repository);

  /// Returns the space taken, `null` while unknown; the same instance on every call.
  ValueListenable<StorageUsage?> call() => _repository.watchUsage();
}
