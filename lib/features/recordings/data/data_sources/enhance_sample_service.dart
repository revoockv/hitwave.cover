import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/disk_files_data_source.dart';

/// The test clip shipped with the app, copied to a file the audio engine can read.
final class EnhanceSampleService {
  static const String _asset = 'assets/audio/enhance_sample.wav';
  static const String _folderName = 'enhance_sample';
  static const String _rawName = 'raw.wav';
  static const String _enhancedName = 'enhanced.wav';
  static const String _separator = '/';

  final AppFilesDataSource _files;
  final Future<Directory> Function() _cacheFolder;
  final Future<List<int>> Function() _readAsset;

  /// Creates the service on [_files]; the folder and the asset reader can be replaced in tests.
  EnhanceSampleService({
    this._files = const DiskFilesDataSource(),
    Future<Directory> Function()? cacheFolder,
    Future<List<int>> Function()? readAsset,
  }) : _cacheFolder = cacheFolder ?? getTemporaryDirectory,
       _readAsset = readAsset ?? _readBundled;

  /// The raw clip as a file, copied from the app on the first call.
  Future<String> rawPath() async {
    final String raw = await _pathOf(_rawName);
    if (!await _files.exists(raw)) await _files.write(raw, Uint8List.fromList(await _readAsset()));
    return raw;
  }

  /// Where the enhanced clip is written.
  Future<String> enhancedPath() => _pathOf(_enhancedName);

  Future<String> _pathOf(String name) async {
    if (kIsWeb) return '$_folderName$_separator$name';
    final Directory cache = await _cacheFolder();
    return '${cache.path}$_separator$_folderName$_separator$name';
  }

  static Future<List<int>> _readBundled() async {
    final ByteData data = await rootBundle.load(_asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
