import '../../../../core/domain/entities/result.dart';
import '../../../sync/domain/entities/sync_summary.dart';
import '../entities/backup_failure.dart';
import '../repositories/backup_repository.dart';

/// Takes the chosen changes from the opened backup.
final class ApplyImportUseCase {
  final BackupRepository _repository;

  /// Creates an [ApplyImportUseCase].
  ApplyImportUseCase(this._repository);

  /// Makes the changes whose ids are in [chosen].
  Future<Result<SyncSummary, BackupFailure>> call(Set<String> chosen) => _repository.applyImport(chosen);
}
