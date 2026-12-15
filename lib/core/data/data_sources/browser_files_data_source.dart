import 'dart:async';
import 'dart:typed_data';

import 'package:hive_ce/hive_ce.dart';
import 'package:universal_html/html.dart' as html;

import 'app_files_data_source.dart';
import 'local_storage_service.dart';
import 'take_audio_codec.dart';

/// [AppFilesDataSource] in the storage of the browser (IndexedDB, through a lazy Hive box): a browser gives a page no
/// folder. The paths are only names there; a file is in memory only while it is read or written.
final class BrowserFilesDataSource implements AppFilesDataSource {
  static const String _boxName = 'files';
  static const String _sizesBoxName = 'file_sizes';
  static const String _separator = '/';
  static const String _bufferResponse = 'arraybuffer';
  static const String _wavType = 'audio/wav';
  static const String _flacType = 'audio/flac';
  static const String _missingError = 'No such file: ';

  final LocalStorageService _storage;

  LazyBox<dynamic>? _box;

  /// The size of every file in bytes, so the space used is known without reading the files.
  Box<dynamic>? _sizesBox;

  /// Address of the file opened last by the player.
  String? _playing;

  bool _askedToKeep = false;

  /// Creates a [BrowserFilesDataSource].
  BrowserFilesDataSource({required this._storage});

  /// Opens the box; returns this for `registerSingletonAsync`.
  Future<BrowserFilesDataSource> init() async {
    _box = await _storage.openLazyBox(_boxName);
    _sizesBox = await _storage.openBox(_sizesBoxName);
    return this;
  }

  LazyBox<dynamic> get _files => _box!;

  Box<dynamic> get _sizes => _sizesBox!;

  @override
  Future<bool> exists(String path) async => _files.containsKey(path);

  @override
  Future<Uint8List> read(String path) async {
    final Object? bytes = await _files.get(path);
    if (bytes is! Uint8List) throw FormatException('$_missingError$path');
    return bytes;
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    _askToKeep();
    // The box stores the whole buffer behind a list, so a part of a bigger buffer is copied out first.
    final bool isWhole = bytes.lengthInBytes == bytes.buffer.lengthInBytes;
    await _files.put(path, isWhole ? bytes : Uint8List.fromList(bytes));
    await _sizes.put(path, bytes.length);
  }

  @override
  Future<void> delete(String path) async {
    await _files.delete(path);
    await _sizes.delete(path);
  }

  @override
  Future<void> deleteFolder(String folder) async {
    final List<dynamic> paths = _files.keys
        .where((dynamic path) => path is String && path.startsWith('$folder$_separator'))
        .toList();
    await _files.deleteAll(paths);
    await _sizes.deleteAll(paths);
  }

  /// The bytes all the files take; a file kept before the sizes were counted is read once to learn its size.
  Future<int> usedBytes() async {
    int total = 0;
    for (final dynamic path in _files.keys.toList()) {
      final Object? size = _sizes.get(path);
      if (size is int) {
        total += size;
        continue;
      }
      final Object? bytes = await _files.get(path);
      final int length = bytes is Uint8List ? bytes.length : 0;
      await _sizes.put(path, length);
      total += length;
    }
    return total;
  }

  @override
  Future<void> move({required String from, required String to}) async {
    await write(to, await read(from));
    await delete(from);
  }

  @override
  Future<void> keepRecorded({required String recorded, required String path}) async {
    final html.HttpRequest request = await html.HttpRequest.request(recorded, responseType: _bufferResponse);
    await write(path, (request.response as ByteBuffer).asUint8List());
    html.Url.revokeObjectUrl(recorded);
  }

  @override
  Future<Uri> playableUri(String path) async {
    final String type = TakeAudioCodec.isFlacPath(path) ? _flacType : _wavType;
    final html.Blob blob = html.Blob(<Object>[await read(path)], type);
    final String? last = _playing;
    if (last != null) html.Url.revokeObjectUrl(last);
    final String url = _playing = html.Url.createObjectUrlFromBlob(blob);
    return Uri.parse(url);
  }

  /// Asks the browser, once there is a take to lose, not to delete the data of the app when space runs low.
  void _askToKeep() {
    if (_askedToKeep) return;
    _askedToKeep = true;
    unawaited(html.window.navigator.storage?.persist().then<void>((_) {}, onError: (Object _) {}));
  }
}
