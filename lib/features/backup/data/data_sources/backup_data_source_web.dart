import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:universal_html/html.dart' as html;

import 'backup_data_source.dart';

/// Web implementation of [BackupDataSource] using `file_picker` with
/// browser-compatible file handling.
///
/// On web, `dart:io` is unavailable, so the picked file comes back as bytes. For export, the
/// repository triggers a browser download directly.
final class BackupDataSourceWeb implements BackupDataSource {
  static const List<String> _allowedExtensions = <String>['json', 'zip'];
  static const Duration _downloadTime = Duration(minutes: 1);
  static const String _anchorTag = 'a';

  @override
  bool get supportsDirectorySelection => false;

  @override
  Future<PickedBackupFile?> pickBackupFile() async {
    final PlatformFile? file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: _allowedExtensions);
    if (file == null) {
      return null;
    }
    final Uint8List bytes = await file.readAsBytes();
    return PickedBackupFile(name: file.name, path: null, bytes: bytes);
  }

  @override
  Future<String?> pickExportDirectory(String title) async {
    return null;
  }

  @override
  Future<void> triggerExportDownload({required String fileName, required Stream<Uint8List> content}) async {
    // Every part becomes a blob of its own, which the browser may move out of the memory.
    final List<html.Blob> parts = <html.Blob>[
      await for (final Uint8List part in content) html.Blob(<Object>[part]),
    ];
    final String url = html.Url.createObjectUrlFromBlob(html.Blob(parts));

    final html.AnchorElement anchor = html.document.createElement(_anchorTag) as html.AnchorElement;
    anchor.href = url;
    anchor.download = fileName;
    anchor.click();

    // A big file is still being saved when the click returns.
    Timer(_downloadTime, () => html.Url.revokeObjectUrl(url));
  }
}
