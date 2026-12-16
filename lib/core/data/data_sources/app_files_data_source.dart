import 'dart:typed_data';

/// The files of the app (the takes and what is made from them) by their paths: on the disk, or in the storage of the
/// browser. May throw; the repositories convert errors to failures.
abstract interface class AppFilesDataSource {
  /// Whether there is a file at [path].
  Future<bool> exists(String path);

  /// The content of the file at [path].
  Future<Uint8List> read(String path);

  /// Writes [bytes] to [path], replacing the file that is there.
  Future<void> write(String path, Uint8List bytes);

  /// Deletes the file at [path], if there is one.
  Future<void> delete(String path);

  /// Deletes [folder] with everything in it.
  Future<void> deleteFolder(String folder);

  /// Moves the file at [from] to [to].
  Future<void> move({required String from, required String to});

  /// Keeps what the recorder made at [path]; [recorded] is where the recorder says it is (the same path on a disk, an
  /// address in the memory of the page in a browser).
  Future<void> keepRecorded({required String recorded, required String path});

  /// The address a player opens the file at [path] with; it stays valid until the next call.
  Future<Uri> playableUri(String path);
}
