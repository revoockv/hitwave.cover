import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../history/domain/entities/usage_history.dart';
import '../../../history/domain/repositories/history_repository.dart';
import '../../../practice/domain/entities/practice_session.dart';
import '../../../practice/domain/repositories/practice_repository.dart';
import '../../../recordings/domain/entities/imported_recording.dart';
import '../../../recordings/domain/entities/recording.dart';
import '../../../recordings/domain/repositories/recordings_repository.dart';
import '../../../song/domain/entities/cover.dart';
import '../../../song/domain/entities/lyrics_layout.dart';
import '../../../song/domain/entities/song.dart';
import '../../../song/domain/entities/song_failure.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../domain/entities/sync_change.dart';
import '../data_sources/hive_sync_tombstone_service.dart';
import '../models/library_change.dart';
import '../models/library_decisions.dart';
import '../models/library_merge_exception.dart';
import '../models/library_plan_result.dart';
import '../models/sync_counts_model.dart';
import '../models/sync_plan_model.dart';
import '../models/sync_snapshot_model.dart';
import '../models/sync_song_key_model.dart';

/// Takes a snapshot of the library of this device and makes the chosen changes in it, whether the other library came
/// over the network or in a file. Throws when a change cannot be made; the repositories convert it to a failure.
final class LibraryMerger {
  static const String _newSongId = '';
  static const String _separator = '/';

  final SongRepository _songs;
  final RecordingsRepository _recordings;
  final PracticeRepository _practice;
  final HistoryRepository _history;
  final HiveSyncTombstoneService _tombstones;
  final AppFilesDataSource _files;

  /// Creates a [LibraryMerger].
  const LibraryMerger({
    required this._songs,
    required this._recordings,
    required this._practice,
    required this._history,
    required this._tombstones,
    required this._files,
  });

  /// Makes on this device the changes in [chosen] and writes down what the other device must do
  /// and what it must not be sent.
  Future<LibraryDecisions> decide(List<LibraryChange> changes, Set<String> chosen) async {
    final List<SyncSongKeyModel> deleteThere = <SyncSongKeyModel>[];
    final List<SyncSongKeyModel> forgetThere = <SyncSongKeyModel>[];
    final List<Song> updateThere = <Song>[];
    final List<String> deleteCoversThere = <String>[];
    final List<String> forgetCoversThere = <String>[];
    final Set<String> forgetSessionsThere = <String>{};
    final LibraryDecisions decisions = LibraryDecisions(
      plan: SyncPlanModel(
        deleteSongs: deleteThere,
        forgetSongs: forgetThere,
        updateSongs: updateThere,
        deleteCovers: deleteCoversThere,
        forgetCovers: forgetCoversThere,
        forgetSessions: forgetSessionsThere,
      ),
    );

    for (final LibraryChange item in changes) {
      final SyncChange change = item.change;
      final bool isChosen = chosen.contains(change.id);
      final Song? song = item.song;
      final String? coverId = item.coverId;
      switch ((change.subject, change.kind, change.direction)) {
        case (SyncSubject.song, SyncChangeKind.add, SyncDirection.toHere):
          if (!isChosen) decisions.skipSongs.add(item.songKey!);
        case (SyncSubject.song, SyncChangeKind.add, SyncDirection.toThere):
          if (!isChosen) {
            decisions.skipSongsThere.add(item.songKey!);
          } else if (change.restores) {
            forgetThere.add(_songKey(song!));
          }
        case (SyncSubject.song, SyncChangeKind.delete, SyncDirection.toHere):
          if (isChosen) {
            _throwOnFailure(await _songs.deleteSong(songId: song!.id));
            decisions.deletedHere++;
          }
        case (SyncSubject.song, SyncChangeKind.delete, SyncDirection.toThere):
          if (isChosen) deleteThere.add(_songKey(song!));
        case (SyncSubject.song, SyncChangeKind.update, SyncDirection.toHere):
          if (isChosen) {
            await _updateSong(song!.id, item.otherSong!);
            decisions.updatedHere++;
          }
        case (SyncSubject.song, SyncChangeKind.update, SyncDirection.toThere):
          if (isChosen) updateThere.add(song!);
        case (SyncSubject.cover, SyncChangeKind.add, SyncDirection.toHere):
          if (!isChosen) decisions.skipCovers.add(coverId!);
        case (SyncSubject.cover, SyncChangeKind.add, SyncDirection.toThere):
          if (!isChosen) {
            decisions.skipCoversThere.add(coverId!);
          } else if (change.restores) {
            forgetCoversThere.add(coverId!);
          }
        case (SyncSubject.cover, SyncChangeKind.delete, SyncDirection.toHere):
          if (isChosen) {
            _throwOnFailure(await _recordings.deleteRecording(coverId!));
            decisions.deletedHere++;
          }
        case (SyncSubject.cover, SyncChangeKind.delete, SyncDirection.toThere):
          if (isChosen) deleteCoversThere.add(coverId!);
        case (SyncSubject.practice, _, SyncDirection.toHere):
          if (!isChosen) {
            decisions.skipSessions.addAll(item.sessionIds);
          } else if (change.restores) {
            _throwOnFailure(await _practice.forgetDeletedSessions(item.sessionIds));
          }
        case (SyncSubject.practice, _, SyncDirection.toThere):
          if (!isChosen) {
            decisions.skipSessionsThere.addAll(item.sessionIds);
          } else if (change.restores) {
            forgetSessionsThere.addAll(item.sessionIds);
          }
        case (SyncSubject.songsOpened, _, SyncDirection.toHere):
          decisions.skipOpened = !isChosen;
        case (SyncSubject.songsOpened, _, SyncDirection.toThere):
          decisions.skipOpenedThere = !isChosen;
        case (SyncSubject.coversPlayed, _, SyncDirection.toHere):
          decisions.skipPlayed = !isChosen;
        case (SyncSubject.coversPlayed, _, SyncDirection.toThere):
          decisions.skipPlayedThere = !isChosen;
        case (SyncSubject.cover, SyncChangeKind.update, _):
          break; // A cover is never updated.
      }
    }
    return decisions;
  }

  /// [snapshot] without the songs, covers, practice sessions and history the other device must not get.
  static SyncSnapshotModel withoutSkipped(SyncSnapshotModel snapshot, LibraryDecisions decisions) {
    final List<Song> songs = <Song>[
      for (final Song song in snapshot.songs)
        if (!decisions.skipSongsThere.contains(_keyOf(song))) song,
    ];
    final Set<String> songIds = songs.map(_songId).toSet();
    return SyncSnapshotModel(
      songs: songs,
      recordings: <SyncRecordingModel>[
        for (final SyncRecordingModel recording in snapshot.recordings)
          if (songIds.contains(recording.songId) && !decisions.skipCoversThere.contains(recording.id)) recording,
      ],
      sessions: <PracticeSession>[
        for (final PracticeSession session in snapshot.sessions)
          if (songIds.contains(session.songId) && !decisions.skipSessionsThere.contains(session.id)) session,
      ],
      history: UsageHistory(
        songsOpened: decisions.skipOpenedThere ? const <UsageTime>[] : snapshot.history.songsOpened,
        coversPlayed: decisions.skipPlayedThere ? const <UsageTime>[] : snapshot.history.coversPlayed,
      ),
      deletedSongs: snapshot.deletedSongs,
      deletedCovers: snapshot.deletedCovers,
      deletedSessions: snapshot.deletedSessions,
    );
  }

  /// Does on this (hosting) device what the other device's user decided.
  Future<LibraryPlanResult> applyPlan(SyncPlanModel plan) async {
    int deleted = 0;
    int updated = 0;
    final Map<String, Song> songs = <String, Song>{
      for (final Song song in _songs.watchSongs().value) _keyOf(song): song,
    };
    for (final SyncSongKeyModel key in plan.deleteSongs) {
      final Song? song = songs[key.key];
      if (song == null) continue;
      _throwOnFailure(await _songs.deleteSong(songId: song.id));
      deleted++;
    }
    final Set<String> covers = _recordings.watchRecordings().value.map(_recordingId).toSet();
    for (final String id in plan.deleteCovers) {
      if (!covers.contains(id)) continue;
      _throwOnFailure(await _recordings.deleteRecording(id));
      deleted++;
    }
    for (final Song incoming in plan.updateSongs) {
      final Song? song = songs[_keyOf(incoming)];
      if (song == null) continue;
      await _updateSong(song.id, incoming);
      updated++;
    }
    for (final SyncSongKeyModel key in plan.forgetSongs) {
      await _tombstones.forgetSong(key);
    }
    for (final String id in plan.forgetCovers) {
      await _tombstones.forgetCover(id);
    }
    if (plan.forgetSessions.isNotEmpty) {
      _throwOnFailure(await _practice.forgetDeletedSessions(plan.forgetSessions));
    }
    return LibraryPlanResult(deleted: deleted, updated: updated);
  }

  /// Gives the song [songId] the lyrics, album, speed and space above the lyrics of [source].
  Future<void> _updateSong(String songId, Song source) async {
    _throwOnFailure(
      await _songs.updateSong(
        songId: songId,
        author: source.author,
        name: source.name,
        album: source.album,
        lyrics: source.lyrics,
      ),
    );
    for (final LyricsLayout layout in LyricsLayout.values) {
      final double? speed = switch (layout) {
        LyricsLayout.compact => source.scrollSpeed,
        LyricsLayout.wide => source.wideScrollSpeed,
      };
      if (speed != null) {
        _throwOnFailure(await _songs.updateSongScrollSpeed(songId: songId, layout: layout, speed: speed));
      }
      final double? leadIn = switch (layout) {
        LyricsLayout.compact => source.leadIn,
        LyricsLayout.wide => source.wideLeadIn,
      };
      if (leadIn != null) {
        _throwOnFailure(await _songs.updateSongLeadIn(songId: songId, layout: layout, leadIn: leadIn));
      }
    }
  }

  /// Everything of this device to send; covers and sessions of songs that are gone are left out.
  SyncSnapshotModel snapshot() {
    final List<Song> songs = _songs.watchSongs().value;
    final Set<String> songIds = songs.map(_songId).toSet();
    return SyncSnapshotModel(
      songs: songs,
      recordings: _recordings
          .watchRecordings()
          .value
          .where((Recording recording) => songIds.contains(recording.songId))
          .map(SyncRecordingModel.fromEntity)
          .toList(),
      sessions: _practice
          .watchSessions()
          .value
          .where((PracticeSession session) => songIds.contains(session.songId))
          .toList(),
      history: _history.watchHistory().value,
      deletedSongs: _tombstones.deletedSongs(),
      deletedCovers: _tombstones.deletedCovers(),
      deletedSessions: _practice.deletedSessionIds(),
    );
  }

  /// Adds what [remote] has and this device misses, except [skipSongs] (by key), [skipCovers] and
  /// [skipSessions] (by id) and, when asked, the times of the history; the files of its covers are in [folder]. Whatever comes back stops being deleted.
  Future<SyncCountsModel> merge(
    SyncSnapshotModel remote,
    String? folder, {
    Set<String> skipSongs = const <String>{},
    Set<String> skipCovers = const <String>{},
    Set<String> skipSessions = const <String>{},
    bool skipOpened = false,
    bool skipPlayed = false,
  }) async {
    final Map<String, String> localByKey = <String, String>{
      for (final Song song in _songs.watchSongs().value) _keyOf(song): song.id,
    };
    final Map<String, String> songIds = <String, String>{};
    final Map<String, int> newByKey = <String, int>{};
    final List<Song> newSongs = <Song>[];
    final Map<String, int> newIndexOfRemote = <String, int>{};
    for (final Song song in remote.songs) {
      final String key = _keyOf(song);
      if (skipSongs.contains(key)) continue;
      final String? local = localByKey[key];
      if (local != null) {
        songIds[song.id] = local;
        continue;
      }
      final int index = newByKey.putIfAbsent(key, () {
        newSongs.add(
          Song(
            id: _newSongId,
            author: song.author,
            name: song.name,
            album: song.album,
            lyrics: song.lyrics,
            covers: const <Cover>[],
            scrollSpeed: song.scrollSpeed,
            leadIn: song.leadIn,
            wideScrollSpeed: song.wideScrollSpeed,
            wideLeadIn: song.wideLeadIn,
          ),
        );
        return newSongs.length - 1;
      });
      newIndexOfRemote[song.id] = index;
    }
    if (newSongs.isNotEmpty) {
      final Result<List<String>, SongFailure> added = await _songs.addSongs(newSongs);
      final List<String> ids = switch (added) {
        SuccessResult<List<String>, SongFailure>(:final List<String> value) => value,
        FailureResult<List<String>, SongFailure>(:final SongFailure failure) => throw LibraryMergeException(
          failure.name,
        ),
      };
      for (final MapEntry<String, int> entry in newIndexOfRemote.entries) {
        if (entry.value < ids.length) songIds[entry.key] = ids[entry.value];
      }
      for (final Song song in newSongs) {
        await _tombstones.forgetSong(_songKey(song));
      }
    }

    final Set<String> localRecordings = _recordings.watchRecordings().value.map(_recordingId).toSet();
    final List<ImportedRecording> covers = <ImportedRecording>[];
    for (final SyncRecordingModel recording in remote.recordings) {
      final String? songId = songIds[recording.songId];
      if (folder == null || songId == null || localRecordings.contains(recording.id)) continue;
      if (skipCovers.contains(recording.id)) continue;
      final String raw = '$folder$_separator${recording.rawFile}';
      if (!await _files.exists(raw)) continue;
      final String enhanced = '$folder$_separator${recording.enhancedFile}';
      covers.add(
        ImportedRecording(
          id: recording.id,
          songId: songId,
          recordedAt: recording.recordedAt,
          durationSeconds: recording.durationSeconds,
          rawFilePath: raw,
          enhancedFilePath: recording.hasEnhanced && await _files.exists(enhanced) ? enhanced : null,
          keptFromSeconds: recording.keptFromSeconds,
          keptToSeconds: recording.keptToSeconds,
        ),
      );
    }
    if (covers.isNotEmpty) {
      _throwOnFailure(await _recordings.importRecordings(covers));
      for (final ImportedRecording cover in covers) {
        await _tombstones.forgetCover(cover.id!);
      }
    }

    final Set<String> localSessions = _practice.watchSessions().value.map(_sessionId).toSet();
    final List<PracticeSession> sessions = <PracticeSession>[
      for (final PracticeSession session in remote.sessions)
        if (!localSessions.contains(session.id) &&
            !skipSessions.contains(session.id) &&
            songIds[session.songId] != null)
          PracticeSession(
            id: session.id,
            songId: songIds[session.songId]!,
            startedAt: session.startedAt,
            duration: session.duration,
          ),
    ];
    if (sessions.isNotEmpty) _throwOnFailure(await _practice.importSessions(sessions));

    _throwOnFailure(
      await _history.importHistory(
        UsageHistory(
          songsOpened: <UsageTime>[
            for (final UsageTime opened in remote.history.songsOpened)
              if (!skipOpened && songIds[opened.id] != null) UsageTime(id: songIds[opened.id]!, at: opened.at),
          ],
          coversPlayed: skipPlayed ? const <UsageTime>[] : remote.history.coversPlayed,
        ),
      ),
    );

    return SyncCountsModel(songs: newSongs.length, covers: covers.length, sessions: sessions.length);
  }

  static void _throwOnFailure<F extends Enum>(Result<void, F> result) {
    if (result case FailureResult<void, F>(:final F failure)) throw LibraryMergeException(failure.name);
  }

  static String _keyOf(Song song) => SyncSongKeyModel.keyOf(author: song.author, name: song.name);

  static SyncSongKeyModel _songKey(Song song) => SyncSongKeyModel(author: song.author, name: song.name);

  static String _songId(Song song) => song.id;

  static String _recordingId(Recording recording) => recording.id;

  static String _sessionId(PracticeSession session) => session.id;
}
