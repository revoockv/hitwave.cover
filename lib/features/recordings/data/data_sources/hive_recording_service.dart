import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/disk_files_data_source.dart';
import '../../../../core/data/data_sources/local_storage_service.dart';
import '../models/recording_model.dart';
import 'mp3_encoder_service.dart';

/// The recordings library on this device: one Hive map per recording plus its WAV files (and the
/// MP3s made from them for sharing) in `<documents>/recordings/` (`<documents>/<storage folder>/recordings/` when
/// [LocalStorageService.storageFolder] is set).
///
/// A browser has no folders: there the paths are names in the [AppFilesDataSource] of the web version.
final class HiveRecordingService {
  static const String _boxName = 'recordings';
  static const String _folderName = 'recordings';
  static const String _separator = '/';
  static const String _rawSuffix = '_raw.wav';
  static const String _enhancedSuffix = '_enhanced.wav';

  final LocalStorageService _storage;
  final AppFilesDataSource _files;
  final Future<Directory> Function() _documentsFolder;

  Box<dynamic>? _box;

  String? _folder;

  /// Creates the service on [_files]; [documentsFolder] is replaced in tests.
  HiveRecordingService({
    required this._storage,
    this._files = const DiskFilesDataSource(),
    Future<Directory> Function()? documentsFolder,
  }) : _documentsFolder = documentsFolder ?? getApplicationDocumentsDirectory;

  /// Opens the box and creates the folder (not on the web); returns this for `registerSingletonAsync`.
  Future<HiveRecordingService> init() async {
    _box = await _storage.openBox(_boxName);
    if (kIsWeb) {
      _folder = _folderName;
      return this;
    }
    final Directory documents = await _documentsFolder();
    final String storage = LocalStorageService.storageFolder.isEmpty
        ? documents.path
        : '${documents.path}$_separator${LocalStorageService.storageFolder}';
    final Directory folder = await Directory('$storage$_separator$_folderName').create(recursive: true);
    _folder = folder.path;
    return this;
  }

  Box<dynamic> get _recordings => _box!;

  /// Full path of the folder of the WAV files.
  String get folder => _folder!;

  /// File name of the raw take of [id].
  String rawFileOf(String id) => '$id$_rawSuffix';

  /// File name of the enhanced take of [id].
  String enhancedFileOf(String id) => '$id$_enhancedSuffix';

  /// Full path of the raw take of [id].
  String rawPathOf(String id) => '$folder$_separator${rawFileOf(id)}';

  /// Full path of the enhanced take of [id].
  String enhancedPathOf(String id) => '$folder$_separator${enhancedFileOf(id)}';

  /// Every stored recording.
  List<RecordingModel> readAll() => _recordings.values.map(_toModel).toList();

  /// Stores [model], replacing the one with its id.
  Future<void> put(RecordingModel model) => _recordings.put(model.id, model.toMap());

  /// Deletes the recording [id] and its files.
  Future<void> delete(String id) async {
    await _recordings.delete(id);
    for (final String path in <String>[
      rawPathOf(id),
      enhancedPathOf(id),
      Mp3EncoderService.mp3PathOf(rawPathOf(id)),
      Mp3EncoderService.mp3PathOf(enhancedPathOf(id)),
    ]) {
      await _files.delete(path);
    }
  }

  /// Moves the file at [from] to [to].
  Future<void> moveFile({required String from, required String to}) => _files.move(from: from, to: to);

  /// Keeps the raw take of [id] the recorder made at [recorded].
  Future<void> keepRecorded(String id, {required String recorded}) =>
      _files.keepRecorded(recorded: recorded, path: rawPathOf(id));

  /// Whether there is a file at [path].
  Future<bool> hasFile(String path) => _files.exists(path);

  /// Deletes the file at [path], if there is one.
  Future<void> deleteFile(String path) => _files.delete(path);

  RecordingModel _toModel(dynamic value) => RecordingModel.fromStored(value);
}
