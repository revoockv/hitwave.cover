import '../../../sync/domain/entities/sync_change.dart';

/// What a picked backup file has to offer to this device.
final class ImportReview {
  /// Name of the file.
  final String fileName;

  /// What can be taken from it; empty when everything in it is already here.
  final List<SyncChange> changes;

  /// Creates an [ImportReview].
  const ImportReview({required this.fileName, required this.changes});
}
