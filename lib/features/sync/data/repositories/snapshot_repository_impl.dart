import 'package:logger/logger.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../recordings/domain/entities/recording.dart';
import '../../../recordings/domain/repositories/recordings_repository.dart';
import '../../../song/domain/entities/song.dart';
import '../../domain/entities/library_snapshot.dart';
import '../../domain/entities/sync_change.dart';
import '../../domain/entities/sync_failure.dart';
import '../../domain/entities/sync_summary.dart';
import '../../domain/repositories/snapshot_repository.dart';
import '../models/library_change.dart';
import '../models/library_decisions.dart';
import '../models/sync_counts_model.dart';
import '../models/sync_snapshot_model.dart';
import '../models/sync_song_key_model.dart';
import 'library_merger.dart';
import 'snapshot_comparison.dart';

/// [SnapshotRepository] on the same snapshot, comparison and merging as the sync over the network.
final class SnapshotRepositoryImpl implements SnapshotRepository {
  static const String _separator = '/';
  static const String _openLog = 'OpenSnapshot: ';
  static const String _applyLog = 'ApplySnapshot: ';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';

  final LibraryMerger _merger;
  final RecordingsRepository _recordings;
  final AppFilesDataSource _files;
  final Logger _logger;

  /// The snapshot that waits for the user's choices.
  _OpenedSnapshot? _opened;

  /// Creates a [SnapshotRepositoryImpl].
  SnapshotRepositoryImpl({
    required this._merger,
    required this._recordings,
    required this._files,
    required this._logger,
  });

  @override
  LibrarySnapshot takeSnapshot({required bool includeCovers}) {
    final SyncSnapshotModel all = _merger.snapshot();
    final SyncSnapshotModel snapshot = includeCovers ? all : all.withRecordings(const <SyncRecordingModel>[]);
    final Map<String, Recording> recordings = <String, Recording>{
      for (final Recording recording in _recordings.watchRecordings().value) recording.id: recording,
    };
    final List<LibraryFile> files = <LibraryFile>[];
    for (final SyncRecordingModel model in snapshot.recordings) {
      final Recording? recording = recordings[model.id];
      if (recording == null) continue;
      files.add(LibraryFile(name: SyncRecordingModel.archiveName(model.rawFile), path: recording.rawPath));
      final String? enhanced = recording.enhancedPath;
      if (model.hasEnhanced && enhanced != null) {
        files.add(LibraryFile(name: SyncRecordingModel.archiveName(model.enhancedFile), path: enhanced));
      }
    }
    return LibrarySnapshot(text: snapshot.toFileText(DateTime.now()), files: files);
  }

  @override
  Future<Result<List<SyncChange>, SyncFailure>> openSnapshot({
    required String text,
    required String? filesFolder,
  }) async {
    _opened = null;
    try {
      final String? folder = filesFolder == null ? null : '$filesFolder$_separator${SyncRecordingModel.archiveFolder}';
      final SyncSnapshotModel local = _merger.snapshot();
      final SyncSnapshotModel file = await _withUsableCovers(SyncSnapshotModel.fromFileText(text), local, folder);
      final List<LibraryChange> changes = SnapshotComparison.changesFromFile(local, file);
      _opened = _OpenedSnapshot(file: file, folder: folder, changes: changes);
      _logger.i('$_openLog$_successLog${changes.length}');
      return Result.success(<SyncChange>[for (final LibraryChange change in changes) change.change]);
    } on Exception catch (e) {
      _logger.e('$_openLog$_failureLog$e');
      return const Result.failure(SyncFailure.notABackup);
    }
  }

  @override
  Future<Result<SyncSummary, SyncFailure>> applySnapshot(Set<String> chosen) async {
    final _OpenedSnapshot? opened = _opened;
    _opened = null;
    if (opened == null) return const Result.failure(SyncFailure.nothingWaits);
    try {
      final LibraryDecisions decisions = await _merger.decide(opened.changes, chosen);
      final SyncCountsModel received = await _merger.merge(
        opened.file,
        opened.folder,
        skipSongs: decisions.skipSongs,
        skipCovers: decisions.skipCovers,
        skipSessions: decisions.skipSessions,
        skipOpened: decisions.skipOpened,
        skipPlayed: decisions.skipPlayed,
      );
      _logger.i('$_applyLog$_successLog${chosen.length}');
      return Result.success(
        SyncSummary(
          songsReceived: received.songs,
          coversReceived: received.covers,
          sessionsReceived: received.sessions,
          songsSent: 0,
          coversSent: 0,
          sessionsSent: 0,
          deletedHere: decisions.deletedHere,
          updatedHere: decisions.updatedHere,
        ),
      );
    } on Exception catch (e) {
      _logger.e('$_applyLog$_failureLog$e');
      return const Result.failure(SyncFailure.interrupted);
    }
  }

  @override
  void closeSnapshot() => _opened = null;

  /// [file] without the covers whose files did not come with it. A cover imported by an older version of the app got a
  /// new id here: one of the same song and moment is the same cover.
  Future<SyncSnapshotModel> _withUsableCovers(SyncSnapshotModel file, SyncSnapshotModel local, String? folder) async {
    final Set<String> localIds = <String>{for (final SyncRecordingModel cover in local.recordings) cover.id};
    final Map<(String, int), String> localIdOf = <(String, int), String>{
      for (final (:String key, :SyncRecordingModel cover) in _coversOf(local))
        (key, cover.recordedAt.millisecondsSinceEpoch): cover.id,
    };
    final List<SyncRecordingModel> covers = <SyncRecordingModel>[];
    for (final (:String key, :SyncRecordingModel cover) in _coversOf(file)) {
      final String? same = localIdOf[(key, cover.recordedAt.millisecondsSinceEpoch)];
      if (localIds.contains(cover.id)) {
        covers.add(cover);
      } else if (same != null) {
        covers.add(cover.withId(same));
      } else if (folder != null && await _files.exists('$folder$_separator${cover.rawFile}')) {
        covers.add(cover);
      }
    }
    return file.withRecordings(covers);
  }

  /// The covers of [snapshot] with the keys of their songs.
  static Iterable<({String key, SyncRecordingModel cover})> _coversOf(SyncSnapshotModel snapshot) sync* {
    final Map<String, String> keys = <String, String>{
      for (final Song song in snapshot.songs) song.id: SyncSongKeyModel.keyOf(author: song.author, name: song.name),
    };
    for (final SyncRecordingModel cover in snapshot.recordings) {
      final String? key = keys[cover.songId];
      if (key != null) yield (key: key, cover: cover);
    }
  }
}

/// A snapshot that was compared and waits for the user's choices.
final class _OpenedSnapshot {
  final SyncSnapshotModel file;

  /// Folder of the files of its covers; `null` when there are none.
  final String? folder;

  final List<LibraryChange> changes;

  const _OpenedSnapshot({required this.file, required this.folder, required this.changes});
}
