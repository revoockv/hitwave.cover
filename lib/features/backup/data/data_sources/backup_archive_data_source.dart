import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/disk_files_data_source.dart';
import 'parts_output_stream.dart';

/// The content of a backup: the JSON, and — for a ZIP read from disk — the folder its other
/// files were extracted into.
final class OpenedBackup {
  /// The `backup.json` text.
  final String json;

  /// Folder of the extracted files (archive names are relative to it); `null` when nothing was
  /// extracted. The caller deletes it when done.
  final String? extractedFolder;

  /// Creates an [OpenedBackup].
  const OpenedBackup({required this.json, required this.extractedFolder});
}

/// Writes and reads backup files: plain `backup.json`, or `backup.zip` with `backup.json` and the
/// recordings. ZIP files are streamed from and to disk, so long recordings never sit in memory.
final class BackupArchiveDataSource {
  /// Name of the JSON file of a backup, also inside a ZIP.
  static const String jsonName = 'backup.json';
  static const String _zipExtension = '.zip';
  static const String _tempPrefix = 'hitwave_backup_';
  static const String _browserFolder = 'backup_import';
  static const String _separator = '/';
  static const String _noJsonError = 'The archive has no backup.json';

  final AppFilesDataSource _files;

  /// Creates the data source on [_files].
  BackupArchiveDataSource({this._files = const DiskFilesDataSource()});

  /// Writes [json] to the file at [path].
  Future<void> writeJson({required String path, required String json}) => File(path).writeAsString(json);

  /// Writes a ZIP at [path] with [json] as `backup.json` and every file of [files]
  /// (archive name → file on disk).
  Future<void> writeZip({required String path, required String json, required Map<String, String> files}) async {
    final ZipFileEncoder encoder = ZipFileEncoder()..create(path);
    try {
      encoder.addArchiveFile(ArchiveFile.string(jsonName, json));
      for (final MapEntry<String, String> file in files.entries) {
        await encoder.addFile(File(file.value), file.key);
      }
    } finally {
      await encoder.close();
    }
  }

  /// Whether the file called [name] is a ZIP backup.
  bool isZip(String name) => name.toLowerCase().endsWith(_zipExtension);

  /// Opens the backup at [path]: a JSON file is read; a ZIP is extracted to a temporary folder.
  Future<OpenedBackup> openFile(String path) async {
    if (!isZip(path)) {
      return OpenedBackup(json: await File(path).readAsString(), extractedFolder: null);
    }
    final Directory folder = await Directory.systemTemp.createTemp(_tempPrefix);
    final InputFileStream input = InputFileStream(path);
    try {
      final Archive archive = ZipDecoder().decodeStream(input);
      await extractArchiveToDisk(archive, folder.path);
    } finally {
      await input.close();
    }
    final File json = File('${folder.path}$_separator$jsonName');
    if (!await json.exists()) {
      await folder.delete(recursive: true);
      throw const FormatException(_noJsonError);
    }
    return OpenedBackup(json: await json.readAsString(), extractedFolder: folder.path);
  }

  /// The parts of a ZIP like the one of [writeZip], for the download of a browser; one file is in memory at a time.
  Stream<Uint8List> zipParts({required String json, required Map<String, String> files}) async* {
    final PartsOutputStream output = PartsOutputStream();
    final ZipEncoder encoder = ZipEncoder()
      ..startEncode(output)
      ..add(ArchiveFile.string(jsonName, json));
    yield output.takePart();
    for (final MapEntry<String, String> file in files.entries) {
      final Uint8List bytes = await _files.read(file.value);
      encoder.add(ArchiveFile.noCompress(file.key, bytes.length, bytes));
      yield output.takePart();
    }
    encoder.endEncode();
    yield output.takePart();
  }

  /// Opens a backup given as [bytes] (web); the recordings of a ZIP are extracted into the storage of the browser.
  Future<OpenedBackup> openBytes({required String name, required Uint8List bytes}) async {
    if (!isZip(name)) {
      return OpenedBackup(json: utf8.decode(bytes), extractedFolder: null);
    }
    final Archive archive = ZipDecoder().decodeBytes(bytes);
    final Uint8List? json = archive.findFile(jsonName)?.readBytes();
    if (json == null) throw const FormatException(_noJsonError);
    // Left over when the page was closed during an import.
    await deleteFolder(_browserFolder);
    for (final ArchiveFile file in archive.files) {
      final Uint8List? content = file.isFile && file.name != jsonName ? file.readBytes() : null;
      if (content != null) await _files.write('$_browserFolder$_separator${file.name}', content);
    }
    return OpenedBackup(json: utf8.decode(json), extractedFolder: _browserFolder);
  }

  /// Deletes a folder made by [openFile] or [openBytes].
  Future<void> deleteFolder(String folder) => _files.deleteFolder(folder);
}
