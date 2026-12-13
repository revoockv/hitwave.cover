import 'dart:io';
import 'dart:typed_data';

import 'app_files_data_source.dart';

/// [AppFilesDataSource] on the file system.
final class DiskFilesDataSource implements AppFilesDataSource {
  /// Creates a [DiskFilesDataSource].
  const DiskFilesDataSource();

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<Uint8List> read(String path) => File(path).readAsBytes();

  @override
  Future<void> write(String path, Uint8List bytes) async {
    final File file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<void> delete(String path) async {
    final File file = File(path);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteFolder(String folder) => Directory(folder).delete(recursive: true);

  /// Moves the file (copies when the paths are on different volumes).
  @override
  Future<void> move({required String from, required String to}) async {
    final File source = File(from);
    try {
      await source.rename(to);
    } on FileSystemException {
      await source.copy(to);
      await source.delete();
    }
  }

  /// The recorder has written the file itself.
  @override
  Future<void> keepRecorded({required String recorded, required String path}) async {
    if (recorded != path) await move(from: recorded, to: path);
  }

  @override
  Future<Uri> playableUri(String path) async => Uri.file(path);
}
