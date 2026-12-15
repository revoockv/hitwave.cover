import '../repositories/storage_repository.dart';

/// Use case that measures the space the app takes in the browser again.
final class RefreshStorageUsageUseCase {
  final StorageRepository _repository;

  /// Creates a [RefreshStorageUsageUseCase].
  RefreshStorageUsageUseCase(this._repository);

  /// Measures the space; the result comes through `WatchStorageUsageUseCase`.
  Future<void> call() => _repository.refreshUsage();
}
