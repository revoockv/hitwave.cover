import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../../../core/data/data_sources/system_files_data_source.dart';
import '../../../../core/domain/entities/disposable_resource.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../sync/domain/entities/library_snapshot.dart';
import '../../../sync/domain/entities/sync_change.dart';
import '../../../sync/domain/entities/sync_failure.dart';
import '../../../sync/domain/entities/sync_summary.dart';
import '../../../sync/domain/repositories/snapshot_repository.dart';
import '../../domain/entities/backup_failure.dart';
import '../../domain/entities/import_review.dart';
import '../../domain/entities/songbook_labels.dart';
import '../../../song/domain/entities/song.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../domain/repositories/backup_repository.dart';
import '../data_sources/backup_archive_data_source.dart';
import '../data_sources/backup_data_source.dart';
import '../data_sources/songbook_pdf_data_source.dart';
import '../models/songbook_song_model.dart';

/// Implementation of [BackupRepository] on top of [SnapshotRepository].
///
/// Exports the library to `backup.json`, or — with takes — to `backup.zip` holding `backup.json` and the WAV files.
/// An import compares either file with the library and takes what the user chose. File picker operations are
/// encapsulated internally — the interface exposes no file paths.
final class BackupRepositoryImpl implements BackupRepository, DisposableResource {
  static const String _statusIdle = 'idle';
  static const String _statusExporting = 'exporting';
  static const String _statusImporting = 'importing';
  static const String _statusSuccess = 'success';
  static const String _statusCancelled = 'cancelled';
  static const String _statusFailed = 'failed';
  static const String _jsonFileName = 'backup.json';
  static const String _zipFileName = 'backup.zip';
  static const String _separator = '/';

  static const String _songbookFilePrefix = 'hitwave_cover_songbook_';
  static const String _pdfExtension = '.pdf';
  static const String _exportLog = 'ExportBackup: ';
  static const String _songbookLog = 'ExportSongbook: ';
  static const String _shareLog = 'ShareBackup: ';
  static const String _importLog = 'ImportBackup: ';
  static const String _startLog = 'starting';
  static const String _cancelledLog = 'cancelled by user';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';
  static const String _shareFolderPrefix = 'hitwave_backup_';
  static const String _shareFilePrefix = 'hitwave_cover_backup_';
  static const String _jsonExtension = '.json';
  static const String _zipExtension = '.zip';
  static const String _dateSeparator = '-';
  static const String _zero = '0';
  static const int _twoDigits = 2;

  final SnapshotRepository _snapshots;
  final BackupDataSource _dataSource;
  final BackupArchiveDataSource _archive;
  final SystemFilesDataSource _system;
  final SongRepository _songs;
  final SongbookPdfDataSource _songbook;
  final Logger _logger;

  final ValueNotifier<String> _status = ValueNotifier<String>(_statusIdle);

  /// Folder the ZIP opened by [openImport] was extracted into, deleted when the import ends.
  String? _extractedFolder;

  /// Creates a new [BackupRepositoryImpl].
  BackupRepositoryImpl({
    required this._snapshots,
    required this._dataSource,
    required this._archive,
    required this._system,
    required this._songs,
    required this._songbook,
    required this._logger,
  });

  /// Releases the status state.
  @override
  void dispose() {
    unawaited(_closeImport());
    _status.dispose();
  }

  @override
  ValueListenable<String> watchStatus() => _status;

  @override
  Future<Result<void, BackupFailure>> exportSongs({
    required bool includeRecordings,
    required String pickerTitle,
  }) async {
    _logger.i('$_exportLog$_startLog');
    try {
      _status.value = _statusExporting;
      final LibrarySnapshot snapshot = _snapshots.takeSnapshot(includeCovers: includeRecordings);
      final String fileName = snapshot.files.isEmpty ? _jsonFileName : _zipFileName;
      if (_dataSource.supportsDirectorySelection) {
        final String? folder = await _dataSource.pickExportDirectory(pickerTitle);
        if (folder == null) {
          _logger.i('$_exportLog$_cancelledLog');
          _status.value = _statusCancelled;
          return Result.ok;
        }
        await _write(snapshot, '$folder$_separator$fileName');
      } else {
        await _dataSource.triggerExportDownload(
          fileName: fileName,
          content: snapshot.files.isEmpty
              ? Stream<Uint8List>.value(utf8.encode(snapshot.text))
              : _archive.zipParts(json: snapshot.text, files: _pathsOf(snapshot)),
        );
      }
      _logger.i('$_exportLog$_successLog$fileName');
      _status.value = _statusSuccess;
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_exportLog$_failureLog$e');
      _status.value = _statusFailed;
      return const Result.failure(BackupFailure.exportSongs);
    }
  }

  @override
  Future<Result<void, BackupFailure>> exportSongbook({
    required SongbookLabels labels,
    required String pickerTitle,
  }) async {
    final List<Song> songs = _songs.watchSongs().value;
    if (songs.isEmpty) return const Result.failure(BackupFailure.noSongs);
    _logger.i('$_songbookLog$_startLog');
    try {
      final String fileName = '$_songbookFilePrefix${_date(DateTime.now())}$_pdfExtension';
      String? folder;
      if (_dataSource.supportsDirectorySelection) {
        folder = await _dataSource.pickExportDirectory(pickerTitle);
        if (folder == null) {
          _logger.i('$_songbookLog$_cancelledLog');
          return Result.ok;
        }
      }
      _status.value = _statusExporting;
      final Uint8List pdf = await _songbook.make(
        songs: <SongbookSongModel>[for (final Song song in songs) SongbookSongModel.fromEntity(song)],
        labels: labels,
      );
      if (folder != null) {
        await File('$folder$_separator$fileName').writeAsBytes(pdf, flush: true);
      } else {
        await _dataSource.triggerExportDownload(fileName: fileName, content: Stream<Uint8List>.value(pdf));
      }
      _logger.i('$_songbookLog$_successLog$fileName');
      _status.value = _statusSuccess;
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_songbookLog$_failureLog$e');
      _status.value = _statusFailed;
      return const Result.failure(BackupFailure.exportSongbook);
    }
  }

  @override
  Future<Result<void, BackupFailure>> shareBackup({required bool includeRecordings}) async {
    _logger.i('$_shareLog$_startLog');
    try {
      _status.value = _statusExporting;
      final LibrarySnapshot snapshot = _snapshots.takeSnapshot(includeCovers: includeRecordings);
      final Directory folder = await Directory.systemTemp.createTemp(_shareFolderPrefix);
      final String extension = snapshot.files.isEmpty ? _jsonExtension : _zipExtension;
      final String fileName = '$_shareFilePrefix${_date(DateTime.now())}$extension';
      final String filePath = '${folder.path}$_separator$fileName';
      await _write(snapshot, filePath);
      _status.value = _statusSuccess;
      await _system.shareFile(path: filePath, fileName: fileName, text: null);
      _logger.i('$_shareLog$_successLog$fileName');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_shareLog$_failureLog$e');
      _status.value = _statusFailed;
      return const Result.failure(BackupFailure.shareBackup);
    }
  }

  @override
  Future<Result<ImportReview?, BackupFailure>> openImport() async {
    _logger.i('$_importLog$_startLog');
    await _closeImport();
    try {
      _status.value = _statusImporting;
      final PickedBackupFile? file = await _dataSource.pickBackupFile();
      if (file == null) {
        _logger.i('$_importLog$_cancelledLog');
        _status.value = _statusCancelled;
        return const Result.success(null);
      }
      final String? path = file.path;
      final OpenedBackup backup = path != null
          ? await _archive.openFile(path)
          : await _archive.openBytes(name: file.name, bytes: file.bytes ?? Uint8List(0));
      _extractedFolder = backup.extractedFolder;
      final Result<List<SyncChange>, SyncFailure> opened = await _snapshots.openSnapshot(
        text: backup.json,
        filesFolder: backup.extractedFolder,
      );
      switch (opened) {
        case SuccessResult<List<SyncChange>, SyncFailure>(:final List<SyncChange> value):
          _status.value = _statusIdle;
          return Result.success(ImportReview(fileName: file.name, changes: value));
        case FailureResult<List<SyncChange>, SyncFailure>():
          await _closeImport();
          _status.value = _statusFailed;
          return const Result.failure(BackupFailure.notABackup);
      }
    } on Exception catch (e) {
      _logger.e('$_importLog$_failureLog$e');
      await _closeImport();
      _status.value = _statusFailed;
      return Result.failure(e is FormatException ? BackupFailure.notABackup : BackupFailure.importSongs);
    }
  }

  @override
  Future<Result<SyncSummary, BackupFailure>> applyImport(Set<String> chosen) async {
    _status.value = _statusImporting;
    final Result<SyncSummary, SyncFailure> applied = await _snapshots.applySnapshot(chosen);
    await _closeImport();
    switch (applied) {
      case SuccessResult<SyncSummary, SyncFailure>(:final SyncSummary value):
        _logger.i('$_importLog$_successLog${chosen.length}');
        _status.value = _statusSuccess;
        return Result.success(value);
      case FailureResult<SyncSummary, SyncFailure>():
        _status.value = _statusFailed;
        return const Result.failure(BackupFailure.importSongs);
    }
  }

  @override
  Future<void> cancelImport() async {
    _logger.i('$_importLog$_cancelledLog');
    await _closeImport();
    _status.value = _statusCancelled;
  }

  /// Writes [snapshot] to the file at [path]: a ZIP when it has files, else a JSON.
  Future<void> _write(LibrarySnapshot snapshot, String path) => snapshot.files.isEmpty
      ? _archive.writeJson(path: path, json: snapshot.text)
      : _archive.writeZip(path: path, json: snapshot.text, files: _pathsOf(snapshot));

  /// Name in the archive → path on the device of every file of [snapshot].
  static Map<String, String> _pathsOf(LibrarySnapshot snapshot) => <String, String>{
    for (final LibraryFile file in snapshot.files) file.name: file.path,
  };

  /// Forgets the opened backup and deletes the files extracted from it.
  Future<void> _closeImport() async {
    _snapshots.closeSnapshot();
    final String? folder = _extractedFolder;
    _extractedFolder = null;
    if (folder == null) return;
    try {
      await _archive.deleteFolder(folder);
    } on Exception catch (e) {
      _logger.w('$_importLog$_failureLog$e');
    }
  }

  /// `2026-11-13` of [time], for the name of a shared backup.
  static String _date(DateTime time) => <int>[
    time.year,
    time.month,
    time.day,
  ].map((int part) => part.toString().padLeft(_twoDigits, _zero)).join(_dateSeparator);
}
