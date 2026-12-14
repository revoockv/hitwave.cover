/// What the plan of the other device did here.
final class LibraryPlanResult {
  /// Songs and covers deleted.
  final int deleted;

  /// Songs updated.
  final int updated;

  /// Creates a [LibraryPlanResult].
  const LibraryPlanResult({required this.deleted, required this.updated});
}
