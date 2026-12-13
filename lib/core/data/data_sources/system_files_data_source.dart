import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_files_data_source.dart';
import 'disk_files_data_source.dart';

/// The system share sheet and the file manager.
final class SystemFilesDataSource {
  static const String _shareFolderPrefix = 'hitwave_share_';
  static const String _separator = '/';
  static const MethodChannel _macosShare = MethodChannel('hitwave/share');
  static const String _shareFileMethod = 'shareFile';
  static const String _mp3Type = 'audio/mpeg';
  static const String _pathArgument = 'path';
  static const String _textArgument = 'text';

  final AppFilesDataSource _files;

  /// The folder of the copy shared last; deleted at the next share.
  Directory? _lastShareFolder;

  /// Creates the data source that shares [_files].
  SystemFilesDataSource({this._files = const DiskFilesDataSource()});

  /// Opens the share sheet with the file at [path], named [fileName], and [text]; returns
  /// whether [text] went onto the clipboard instead (macOS).
  ///
  /// The share sheet of some systems (macOS) takes the name of the file on disk, so a copy with
  /// [fileName] is shared from a temporary folder. On macOS the app's own channel
  /// (MainFlutterWindow.swift) shares only the file and copies [text] for pasting as the caption. A browser that
  /// cannot share files downloads the file instead.
  Future<bool> shareFile({required String path, required String fileName, required String? text}) async {
    if (kIsWeb) {
      await _share(XFile.fromData(await _files.read(path), name: fileName, mimeType: _mp3Type), fileName, text);
      return false;
    }
    await _deleteLastCopy();
    final Directory folder = await Directory.systemTemp.createTemp(_shareFolderPrefix);
    _lastShareFolder = folder;
    final File copy = await File(path).copy('${folder.path}$_separator$fileName');
    if (Platform.isMacOS) {
      return await _macosShare.invokeMethod<bool>(_shareFileMethod, <String, String?>{
            _pathArgument: copy.path,
            _textArgument: text,
          }) ??
          false;
    }
    await _share(XFile(copy.path, name: fileName), fileName, text);
    return false;
  }

  static Future<void> _share(XFile file, String fileName, String? text) =>
      SharePlus.instance.share(ShareParams(files: <XFile>[file], fileNameOverrides: <String>[fileName], text: text));

  /// Whether a folder can be opened in the file manager (desktop).
  bool get canOpenFolder => !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  /// Opens [folder] in the file manager; `false` when the system refused.
  Future<bool> openFolder(String folder) => launchUrl(Uri.directory(folder));

  /// Deletes the copy shared last; the receiving app has taken it by now.
  Future<void> _deleteLastCopy() async {
    final Directory? folder = _lastShareFolder;
    _lastShareFolder = null;
    try {
      if (folder != null && await folder.exists()) await folder.delete(recursive: true);
    } on FileSystemException {
      // A temporary folder the system cleans up anyway.
    }
  }
}
