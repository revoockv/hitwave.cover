import '../../../../core/domain/entities/result.dart';
import '../entities/backup_failure.dart';
import '../entities/songbook_labels.dart';
import '../repositories/backup_repository.dart';

/// Use case that makes a PDF songbook of every song and saves it where the user picks.
final class ExportSongbookUseCase {
  final BackupRepository _repository;

  /// Creates an [ExportSongbookUseCase].
  ExportSongbookUseCase(this._repository);

  /// Makes and saves the songbook; [labels] are the words printed in it, [pickerTitle] titles the folder picker.
  Future<Result<void, BackupFailure>> call({required SongbookLabels labels, required String pickerTitle}) =>
      _repository.exportSongbook(labels: labels, pickerTitle: pickerTitle);
}
