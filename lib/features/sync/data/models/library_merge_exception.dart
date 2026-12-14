/// A chosen change that could not be made, with the [reason].
final class LibraryMergeException implements Exception {
  static const String _prefix = 'The library could not be changed: ';

  /// Name of the failure of the repository that refused.
  final String reason;

  /// Creates a [LibraryMergeException].
  const LibraryMergeException(this.reason);

  @override
  String toString() => '$_prefix$reason';
}
