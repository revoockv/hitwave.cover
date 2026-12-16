import 'package:flutter/foundation.dart' show ValueListenable;

import '../../../../core/domain/entities/result.dart';
import '../../../sync/domain/entities/sync_summary.dart';
import '../entities/backup_failure.dart';
import '../entities/songbook_labels.dart';
import '../entities/import_review.dart';

/// Defines the contract for backup and restore operations via files.
///
/// A backup holds the songs, the practice, the history and, when asked, the takes. An import takes from it what the user
/// chooses. File picker operations are encapsulated within the repository — no file paths are exposed to the interface.
abstract interface class BackupRepository {
  /// The current backup status.
  ///
  /// Holds a [String] describing the current state: idle, exporting,
  /// importing, success, or an error message.
  ValueListenable<String> watchStatus();

  /// Exports all songs to a JSON file in a user-selected directory.
  ///
  /// Prompts the user to select an export directory via file picker,
  /// then writes all songs to a `backup.json` file within that directory.
  /// Returns [SuccessResult] on success, or [FailureResult] with an error
  /// message when the export fails.
  ///
  /// With [includeRecordings], the recordings of the songs are added and the file becomes a
  /// `backup.zip` with their WAV files (only where the device has a file system).
  Future<Result<void, BackupFailure>> exportSongs({required bool includeRecordings, required String pickerTitle});

  /// Lets the user pick a backup file (`backup.json`, or `backup.zip` with takes) and compares it with the library.
  ///
  /// Nothing is imported yet: the review lists what can be taken from the file, and [applyImport] or [cancelImport]
  /// follows. Returns `null` when the user cancelled the picker.
  Future<Result<ImportReview?, BackupFailure>> openImport();

  /// Takes from the backup opened by [openImport] the changes whose ids are in [chosen].
  Future<Result<SyncSummary, BackupFailure>> applyImport(Set<String> chosen);

  /// Drops the backup opened by [openImport] without importing anything.
  Future<void> cancelImport();

  /// Makes a backup of the songs (a ZIP with the takes when [includeRecordings]) and opens the
  /// share sheet with it, so it can go to Google Drive or another app.
  Future<Result<void, BackupFailure>> shareBackup({required bool includeRecordings});

  /// Makes a PDF of every song with its chords and tabs, each from a new page, after contents that link to them, and
  /// saves it in a folder the user picks (titled [pickerTitle]), or downloads it in a browser. [labels] are the words
  /// printed in it. Returns [BackupFailure.noSongs] when the library is empty.
  Future<Result<void, BackupFailure>> exportSongbook({required SongbookLabels labels, required String pickerTitle});
}
