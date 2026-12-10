import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

/// The test clip shipped with the app, copied to a file the audio engine can read.
final class EnhanceSampleService {
  static const String _asset = 'assets/audio/enhance_sample.wav';
  static const String _folderName = 'enhance_sample';
  static const String _rawName = 'raw.wav';
  static const String _enhancedName = 'enhanced.wav';
  static const String _separator = '/';

  final Future<Directory> Function() _cacheFolder;
  final Future<List<int>> Function() _readAsset;

  /// Creates the service; the folder and the asset reader can be replaced in tests.
  EnhanceSampleService({Future<Directory> Function()? cacheFolder, Future<List<int>> Function()? readAsset})
    : _cacheFolder = cacheFolder ?? getTemporaryDirectory,
      _readAsset = readAsset ?? _readBundled;

  /// The raw clip as a file, copied from the app on the first call.
  Future<String> rawPath() async {
    final File raw = File(await _pathOf(_rawName));
    if (!await raw.exists()) {
      await raw.parent.create(recursive: true);
      await raw.writeAsBytes(await _readAsset(), flush: true);
    }
    return raw.path;
  }

  /// Where the enhanced clip is written.
  Future<String> enhancedPath() => _pathOf(_enhancedName);

  Future<String> _pathOf(String name) async {
    final Directory cache = await _cacheFolder();
    return '${cache.path}$_separator$_folderName$_separator$name';
  }

  static Future<List<int>> _readBundled() async {
    final ByteData data = await rootBundle.load(_asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
