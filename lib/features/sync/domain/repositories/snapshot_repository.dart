import '../../../../core/domain/entities/result.dart';
import '../entities/library_snapshot.dart';
import '../entities/sync_change.dart';
import '../entities/sync_failure.dart';
import '../entities/sync_summary.dart';

/// Writes the whole library (songs, covers, practice, history and what was deleted) as one text and takes from such a
/// text what the user chooses. It works without a connection to the other device, on every platform.
abstract interface class SnapshotRepository {
  /// The library of this device now, with the files of the covers when [includeCovers].
  LibrarySnapshot takeSnapshot({required bool includeCovers});

  /// Compares the library with the snapshot [text], whose covers are extracted into [filesFolder] (`null` when it has
  /// none), and returns what can be taken from it. Changes nothing; [applySnapshot] or [closeSnapshot] follows.
  Future<Result<List<SyncChange>, SyncFailure>> openSnapshot({required String text, required String? filesFolder});

  /// Makes the changes of the opened snapshot whose ids are in [chosen].
  Future<Result<SyncSummary, SyncFailure>> applySnapshot(Set<String> chosen);

  /// Forgets the opened snapshot.
  void closeSnapshot();
}
