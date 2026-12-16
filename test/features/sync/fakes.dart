import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/features/history/domain/entities/usage_history.dart';
import 'package:hitwave.cover/features/history/domain/repositories/history_repository.dart';
import 'package:hitwave.cover/features/practice/domain/entities/practice_session.dart';
import 'package:hitwave.cover/features/practice/domain/repositories/practice_repository.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/imported_recording.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording_status.dart';
import 'package:hitwave.cover/features/recordings/domain/repositories/recordings_repository.dart';
import 'package:hitwave.cover/features/song/domain/entities/cover.dart';
import 'package:hitwave.cover/features/song/domain/entities/lyrics_layout.dart';
import 'package:hitwave.cover/features/song/domain/entities/song.dart';
import 'package:hitwave.cover/features/song/domain/entities/song_id_change.dart';
import 'package:hitwave.cover/features/song/domain/repositories/song_repository.dart';
import 'package:hitwave.cover/features/song/domain/entities/song_failure.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recordings_failure.dart';
import 'package:hitwave.cover/features/practice/domain/entities/practice_failure.dart';
import 'package:hitwave.cover/features/history/domain/entities/history_failure.dart';

Song song(String id, String author, String name, {String lyrics = 'la la', double? speed}) =>
    Song(id: id, author: author, name: name, lyrics: lyrics, covers: const <Cover>[], scrollSpeed: speed);

/// Songs in memory; added songs get the ids `new-1`, `new-2`…
final class FakeSongs implements SongRepository {
  final ValueNotifier<List<Song>> songs;
  final StreamController<SongIdChange> changes = StreamController<SongIdChange>.broadcast();
  int _next = 0;

  FakeSongs(List<Song> initial) : songs = ValueNotifier<List<Song>>(initial);

  @override
  ValueListenable<List<Song>> watchSongs() => songs;

  @override
  Stream<SongIdChange> watchSongIdChanges() => changes.stream;

  @override
  Future<Result<List<String>, SongFailure>> addSongs(List<Song> added) async {
    final List<String> ids = <String>[for (final Song _ in added) 'new-${++_next}'];
    songs.value = <Song>[
      ...songs.value,
      for (int i = 0; i < added.length; i++) song(ids[i], added[i].author, added[i].name, lyrics: added[i].lyrics),
    ];
    return Result.success(ids);
  }

  @override
  Future<Result<void, SongFailure>> deleteSong({required String songId}) async {
    final Song deleted = songs.value.singleWhere((Song s) => s.id == songId);
    songs.value = songs.value.where((Song s) => s.id != songId).toList();
    changes.add(SongDeletedIdChange(songId, author: deleted.author, name: deleted.name));
    return Result.ok;
  }

  @override
  Future<Result<void, SongFailure>> updateSong({
    required String songId,
    required String author,
    required String name,
    String? album,
    required String lyrics,
  }) async {
    songs.value = <Song>[
      for (final Song s in songs.value) s.id == songId ? song(s.id, author, name, lyrics: lyrics) : s,
    ];
    return Result.ok;
  }

  @override
  Future<Result<void, SongFailure>> updateSongScrollSpeed({
    required String songId,
    required LyricsLayout layout,
    required double speed,
  }) async => Result.ok;

  @override
  Future<Result<void, SongFailure>> updateSongLeadIn({
    required String songId,
    required LyricsLayout layout,
    required double leadIn,
  }) async => Result.ok;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Recordings in a folder of their own; imports move the files in.
final class FakeRecordings implements RecordingsRepository {
  final Directory folder;
  final ValueNotifier<List<Recording>> recordings = ValueNotifier<List<Recording>>(const <Recording>[]);
  final StreamController<String> deletions = StreamController<String>.broadcast();

  FakeRecordings(this.folder);

  /// Paths of the WAV copies made for a device with an older version.
  final List<String> wavCopies = <String>[];

  /// Adds a take with FLAC files, or WAV ones (of a version before 1.4) when not [flac].
  Recording add(String id, String songId, {required bool enhanced, bool flac = false}) {
    final String extension = flac ? 'flac' : 'wav';
    final File raw = File('${folder.path}/${id}_raw.$extension')..writeAsBytesSync(<int>[1, 2, 3]);
    final File? better = enhanced
        ? (File('${folder.path}/${id}_enhanced.$extension')..writeAsBytesSync(<int>[4, 5]))
        : null;
    final Recording recording = Recording(
      id: id,
      songId: songId,
      recordedAt: DateTime(2026, 11, 12, 9),
      durationSeconds: 30,
      rawPath: raw.path,
      enhancedPath: better?.path,
      keptFromSeconds: 1,
      keptToSeconds: 29,
      status: enhanced ? RecordingStatus.enhanced : RecordingStatus.enhanceFailed,
      enhanceFailure: null,
    );
    recordings.value = <Recording>[...recordings.value, recording];
    return recording;
  }

  @override
  ValueListenable<List<Recording>> watchRecordings() => recordings;

  @override
  Stream<String> watchRecordingDeletions() => deletions.stream;

  @override
  ValueListenable<String?> watchEnhancingRecording() => ValueNotifier<String?>(null);

  @override
  Future<Result<void, RecordingsFailure>> deleteRecording(String recordingId) async {
    recordings.value = recordings.value.where((Recording r) => r.id != recordingId).toList();
    deletions.add(recordingId);
    return Result.ok;
  }

  @override
  Future<Result<void, RecordingsFailure>> importRecordings(List<ImportedRecording> imported) async {
    for (final ImportedRecording recording in imported) {
      final String id = recording.id!;
      final String raw = '${folder.path}/${id}_raw.${recording.rawFilePath.split('.').last}';
      await File(recording.rawFilePath).rename(raw);
      final String? enhancedFile = recording.enhancedFilePath;
      final String? enhanced = enhancedFile == null
          ? null
          : '${folder.path}/${id}_enhanced.${enhancedFile.split('.').last}';
      if (enhancedFile != null) await File(enhancedFile).rename(enhanced!);
      recordings.value = <Recording>[
        ...recordings.value,
        Recording(
          id: id,
          songId: recording.songId,
          recordedAt: recording.recordedAt,
          durationSeconds: recording.durationSeconds,
          rawPath: raw,
          enhancedPath: enhanced,
          keptFromSeconds: recording.keptFromSeconds,
          keptToSeconds: recording.keptToSeconds,
          status: enhanced == null ? RecordingStatus.enhancing : RecordingStatus.enhanced,
          enhanceFailure: null,
        ),
      ];
    }
    return Result.ok;
  }

  /// A "WAV" copy: the bytes of the take after a `W`.
  @override
  Future<Result<void, RecordingsFailure>> writeWav({required String takePath, required String wavPath}) async {
    if (!File(takePath).existsSync()) return const Result.failure(RecordingsFailure.writeWav);
    await File(wavPath).writeAsBytes(<int>[0x57, ...File(takePath).readAsBytesSync()]);
    wavCopies.add(wavPath);
    return Result.ok;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Practice sessions in memory.
final class FakePractice implements PracticeRepository {
  final ValueNotifier<List<PracticeSession>> sessions;

  FakePractice(List<PracticeSession> initial) : sessions = ValueNotifier<List<PracticeSession>>(initial);

  @override
  ValueListenable<List<PracticeSession>> watchSessions() => sessions;

  final Set<String> deleted = <String>{};

  @override
  Set<String> deletedSessionIds() => Set<String>.of(deleted);

  @override
  Future<Result<void, PracticeFailure>> forgetDeletedSessions(Set<String> ids) async {
    deleted.removeAll(ids);
    return Result.ok;
  }

  @override
  Future<Result<void, PracticeFailure>> deleteSession(String sessionId) async {
    sessions.value = sessions.value.where((PracticeSession s) => s.id != sessionId).toList();
    deleted.add(sessionId);
    return Result.ok;
  }

  @override
  Future<Result<void, PracticeFailure>> importSessions(List<PracticeSession> added) async {
    sessions.value = <PracticeSession>[
      ...sessions.value,
      for (final PracticeSession session in added)
        if (!deleted.contains(session.id)) session,
    ];
    return Result.ok;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// History in memory.
final class FakeHistory implements HistoryRepository {
  final ValueNotifier<UsageHistory> history;

  FakeHistory(UsageHistory initial) : history = ValueNotifier<UsageHistory>(initial);

  @override
  ValueListenable<UsageHistory> watchHistory() => history;

  @override
  Future<Result<void, HistoryFailure>> importHistory(UsageHistory added) async {
    history.value = UsageHistory(
      songsOpened: <UsageTime>[...history.value.songsOpened, ...added.songsOpened],
      coversPlayed: <UsageTime>[...history.value.coversPlayed, ...added.coversPlayed],
    );
    return Result.ok;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PracticeSession session(String id, String songId) =>
    PracticeSession(id: id, songId: songId, startedAt: DateTime(2026, 11, 12, 9), duration: const Duration(minutes: 5));
