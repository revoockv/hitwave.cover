/// A file of a cover that goes with a snapshot.
final class LibraryFile {
  /// Its name in the archive.
  final String name;

  /// Where it is on this device.
  final String path;

  /// Creates a [LibraryFile].
  const LibraryFile({required this.name, required this.path});
}

/// Everything of this device as a backup file holds it.
final class LibrarySnapshot {
  /// The content of the JSON file.
  final String text;

  /// The files of the covers; empty without covers.
  final List<LibraryFile> files;

  /// Creates a [LibrarySnapshot].
  const LibrarySnapshot({required this.text, required this.files});
}
