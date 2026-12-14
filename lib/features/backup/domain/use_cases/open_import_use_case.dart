import '../../../../core/domain/entities/result.dart';
import '../entities/backup_failure.dart';
import '../entities/import_review.dart';
import '../repositories/backup_repository.dart';

/// Lets the user pick a backup file and compares it with the library, without importing anything yet.
final class OpenImportUseCase {
  final BackupRepository _repository;

  /// Creates an [OpenImportUseCase].
  OpenImportUseCase(this._repository);

  /// What can be taken from the picked backup, or `null` when the user cancelled the picker.
  Future<Result<ImportReview?, BackupFailure>> call() => _repository.openImport();
}
