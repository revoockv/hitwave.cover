import '../../../history/domain/entities/usage_history.dart';
import '../../../practice/domain/entities/practice_session.dart';
import '../../../song/domain/entities/song.dart';
import '../../domain/entities/song_difference.dart';
import '../../domain/entities/sync_change.dart';
import '../models/library_change.dart';
import '../models/sync_snapshot_model.dart';
import '../models/sync_song_key_model.dart';

/// Finds what differs between two libraries: this device's and another one's (on the network or in a file). Songs are
/// matched by artist and name, covers and practice sessions by ids. Changes nothing.
abstract final class SnapshotComparison {
  static const String _idSeparator = ':';
  static const String _restoreRef = 'restore';
  static const String _historyRef = 'history';
  static const String _titleSeparator = ' — ';
  static final RegExp _lineEnd = RegExp(r'\r\n?');
  static const String _newLine = '\n';

  /// What the library [local] can take from [file]; nothing goes the other way.
  static List<LibraryChange> changesFromFile(SyncSnapshotModel local, SyncSnapshotModel file) => <LibraryChange>[
    for (final LibraryChange change in changesBetween(local, file))
      if (change.change.direction == SyncDirection.toHere) change.fromFile(),
  ];

  /// Every change between [local] and [remote], those made on this device first. Covers of a song
  /// that is added or deleted go with the song; practice sessions are one change per song each way, and go with a deleted
  /// song that is brought back.
  static List<LibraryChange> changesBetween(SyncSnapshotModel local, SyncSnapshotModel remote) {
    final Map<String, Song> localSongs = <String, Song>{for (final Song song in local.songs) _keyOf(song): song};
    final Map<String, Song> remoteSongs = <String, Song>{for (final Song song in remote.songs) _keyOf(song): song};
    final Map<String, DateTime?> localDeleted = <String, DateTime?>{
      for (final SyncSongKeyModel song in local.deletedSongs) song.key: song.deletedAt,
    };
    final Map<String, DateTime?> remoteDeleted = <String, DateTime?>{
      for (final SyncSongKeyModel song in remote.deletedSongs) song.key: song.deletedAt,
    };
    final List<LibraryChange> here = <LibraryChange>[];
    final List<LibraryChange> there = <LibraryChange>[];

    // Songs.
    for (final MapEntry<String, Song> entry in remoteSongs.entries) {
      final String key = entry.key;
      final Song song = entry.value;
      final Song? mine = localSongs[key];
      final int covers = _coversOf(remote, song.id);
      if (mine == null && localDeleted.containsKey(key)) {
        final LibraryChange delete = _songChange(SyncChangeKind.delete, SyncDirection.toThere, song, key);
        final LibraryChange restore = _songChange(SyncChangeKind.add, SyncDirection.toHere, song, key);
        there.add(delete.withChange(deletedAt: localDeleted[key], excludes: restore.id));
        here.add(restore.withChange(count: covers, restores: true, excludes: delete.id, chosenFirst: false));
      } else if (mine == null) {
        here.add(_songChange(SyncChangeKind.add, SyncDirection.toHere, song, key).withChange(count: covers));
      } else {
        final Set<SongDifference> differences = _differences(mine, song);
        if (differences.isEmpty) continue;
        final LibraryChange take = _songChange(SyncChangeKind.update, SyncDirection.toHere, mine, key, other: song);
        final LibraryChange give = _songChange(SyncChangeKind.update, SyncDirection.toThere, mine, key);
        here.add(take.withChange(differences: differences, excludes: give.id, chosenFirst: false));
        there.add(give.withChange(differences: differences, excludes: take.id, chosenFirst: false));
      }
    }
    for (final MapEntry<String, Song> entry in localSongs.entries) {
      final String key = entry.key;
      final Song song = entry.value;
      if (remoteSongs.containsKey(key)) continue;
      final int covers = _coversOf(local, song.id);
      if (remoteDeleted.containsKey(key)) {
        final LibraryChange delete = _songChange(SyncChangeKind.delete, SyncDirection.toHere, song, key);
        final LibraryChange restore = _songChange(SyncChangeKind.add, SyncDirection.toThere, song, key);
        here.add(delete.withChange(deletedAt: remoteDeleted[key], excludes: restore.id));
        there.add(restore.withChange(count: covers, restores: true, excludes: delete.id, chosenFirst: false));
      } else {
        there.add(_songChange(SyncChangeKind.add, SyncDirection.toThere, song, key).withChange(count: covers));
      }
    }

    // Covers of the songs both devices have.
    void covers(SyncSnapshotModel from, SyncSnapshotModel to, Map<String, Song> songsOfTo, SyncDirection direction) {
      final Map<String, Song> fromById = <String, Song>{for (final Song song in from.songs) song.id: song};
      final Set<String> toCovers = to.recordings.map(_syncRecordingId).toSet();
      final List<LibraryChange> list = direction == SyncDirection.toHere ? here : there;
      final List<LibraryChange> other = direction == SyncDirection.toHere ? there : here;
      final SyncDirection back = direction == SyncDirection.toHere ? SyncDirection.toThere : SyncDirection.toHere;
      for (final SyncRecordingModel cover in from.recordings) {
        final Song? song = fromById[cover.songId];
        if (toCovers.contains(cover.id) || song == null || !songsOfTo.containsKey(_keyOf(song))) continue;
        if (to.deletedCovers.containsKey(cover.id)) {
          final LibraryChange delete = _coverChange(SyncChangeKind.delete, back, cover, song);
          final LibraryChange restore = _coverChange(SyncChangeKind.add, direction, cover, song);
          other.add(delete.withChange(deletedAt: to.deletedCovers[cover.id], excludes: restore.id));
          list.add(restore.withChange(restores: true, excludes: delete.id, chosenFirst: false));
        } else {
          list.add(_coverChange(SyncChangeKind.add, direction, cover, song));
        }
      }
    }

    covers(remote, local, localSongs, SyncDirection.toHere);
    covers(local, remote, remoteSongs, SyncDirection.toThere);

    // Practice sessions.
    here.addAll(_practiceChanges(remote, local, localSongs, localDeleted, SyncDirection.toHere));
    there.addAll(_practiceChanges(local, remote, remoteSongs, remoteDeleted, SyncDirection.toThere));

    // History.
    here.addAll(_historyChanges(remote, local, localSongs, localDeleted, SyncDirection.toHere));
    there.addAll(_historyChanges(local, remote, remoteSongs, remoteDeleted, SyncDirection.toThere));
    return <LibraryChange>[...here, ...there];
  }

  /// The practice sessions of [from] that [to] misses, one change per song; those deleted there are a change of their
  /// own, not ticked. Sessions of a song deleted there are left out: they come back with the song.
  static List<LibraryChange> _practiceChanges(
    SyncSnapshotModel from,
    SyncSnapshotModel to,
    Map<String, Song> songsOfTo,
    Map<String, DateTime?> deletedOfTo,
    SyncDirection direction,
  ) {
    final Map<String, Song> songs = <String, Song>{for (final Song song in from.songs) song.id: song};
    final Set<String> known = to.sessions.map(_sessionId).toSet();
    final Map<String, List<PracticeSession>> added = <String, List<PracticeSession>>{};
    final Map<String, List<PracticeSession>> deleted = <String, List<PracticeSession>>{};
    final Map<String, Song> songOfKey = <String, Song>{};
    for (final PracticeSession session in from.sessions) {
      final Song? song = songs[session.songId];
      if (song == null || known.contains(session.id)) continue;
      final String key = _keyOf(song);
      if (!songsOfTo.containsKey(key) && deletedOfTo.containsKey(key)) continue;
      songOfKey[key] = song;
      (to.deletedSessions.contains(session.id) ? deleted : added)
          .putIfAbsent(key, () => <PracticeSession>[])
          .add(session);
    }
    LibraryChange change(String key, List<PracticeSession> sessions, {required bool restores}) => LibraryChange(
      change: SyncChange(
        id: _changeId(
          SyncChangeKind.add,
          direction,
          SyncSubject.practice,
          restores ? '$_restoreRef$_idSeparator$key' : key,
        ),
        kind: SyncChangeKind.add,
        direction: direction,
        subject: SyncSubject.practice,
        songTitle: _songTitle(songOfKey[key]!),
        count: sessions.length,
        practiceTime: sessions.fold(Duration.zero, (Duration sum, PracticeSession session) => sum + session.duration),
        restores: restores,
        requires: songsOfTo.containsKey(key) ? null : _changeId(SyncChangeKind.add, direction, SyncSubject.song, key),
        chosenFirst: !restores,
      ),
      sessionIds: sessions.map(_sessionId).toSet(),
    );
    return <LibraryChange>[
      for (final MapEntry<String, List<PracticeSession>> entry in added.entries)
        change(entry.key, entry.value, restores: false),
      for (final MapEntry<String, List<PracticeSession>> entry in deleted.entries)
        change(entry.key, entry.value, restores: true),
    ];
  }

  /// The openings of songs and the playbacks of covers that are later in [from] than in [to], one change each.
  static List<LibraryChange> _historyChanges(
    SyncSnapshotModel from,
    SyncSnapshotModel to,
    Map<String, Song> songsOfTo,
    Map<String, DateTime?> deletedOfTo,
    SyncDirection direction,
  ) {
    final Map<String, String> keys = <String, String>{for (final Song song in from.songs) song.id: _keyOf(song)};
    final Set<String> covers = from.recordings.map(_syncRecordingId).toSet();
    final int opened = from.history.songsOpened.where((UsageTime time) {
      final String? key = keys[time.id];
      if (key == null) return false;
      final Song? song = songsOfTo[key];
      return song == null ? !deletedOfTo.containsKey(key) : _isLater(time.at, to.history.songOpenedAt(song.id));
    }).length;
    final int played = from.history.coversPlayed
        .where(
          (UsageTime time) =>
              covers.contains(time.id) &&
              !to.deletedCovers.containsKey(time.id) &&
              _isLater(time.at, to.history.coverPlayedAt(time.id)),
        )
        .length;
    return <LibraryChange>[
      if (opened > 0) _historyChange(SyncSubject.songsOpened, direction, opened),
      if (played > 0) _historyChange(SyncSubject.coversPlayed, direction, played),
    ];
  }

  static LibraryChange _historyChange(SyncSubject subject, SyncDirection direction, int count) => LibraryChange(
    change: SyncChange(
      id: _changeId(SyncChangeKind.add, direction, subject, _historyRef),
      kind: SyncChangeKind.add,
      direction: direction,
      subject: subject,
      count: count,
    ),
  );

  static bool _isLater(DateTime time, DateTime? other) => other == null || time.isAfter(other);

  /// What differs between [here] and [there]: lyrics, album.
  /// The speed and the space above the lyrics are settings of each device, not of the song.
  static Set<SongDifference> _differences(Song here, Song there) => <SongDifference>{
    if (_lyrics(here.lyrics) != _lyrics(there.lyrics)) SongDifference.lyrics,
    if ((here.album ?? '').trim() != (there.album ?? '').trim()) SongDifference.album,
  };

  /// Lyrics without differences that do not show: line endings and spaces at the ends of lines.
  static String _lyrics(String lyrics) => lyrics
      .replaceAll(_lineEnd, _newLine)
      .split(_newLine)
      .map((String line) => line.trimRight())
      .join(_newLine)
      .trim();

  static LibraryChange _songChange(
    SyncChangeKind kind,
    SyncDirection direction,
    Song song,
    String key, {
    Song? other,
  }) => LibraryChange(
    change: SyncChange(
      id: _changeId(kind, direction, SyncSubject.song, key),
      kind: kind,
      direction: direction,
      subject: SyncSubject.song,
      songTitle: _songTitle(song),
    ),
    song: song,
    otherSong: other,
    songKey: key,
  );

  static LibraryChange _coverChange(
    SyncChangeKind kind,
    SyncDirection direction,
    SyncRecordingModel cover,
    Song song,
  ) => LibraryChange(
    change: SyncChange(
      id: _changeId(kind, direction, SyncSubject.cover, cover.id),
      kind: kind,
      direction: direction,
      subject: SyncSubject.cover,
      songTitle: _songTitle(song),
      coverRecordedAt: cover.recordedAt,
    ),
    coverId: cover.id,
  );

  static String _changeId(SyncChangeKind kind, SyncDirection direction, SyncSubject subject, String ref) =>
      '${direction.name}$_idSeparator${kind.name}$_idSeparator${subject.name}$_idSeparator$ref';

  /// The covers of [snapshot] of its song [songId].
  static int _coversOf(SyncSnapshotModel snapshot, String songId) =>
      snapshot.recordings.where((SyncRecordingModel recording) => recording.songId == songId).length;

  static String _songTitle(Song song) => '${song.author}$_titleSeparator${song.name}';

  static String _keyOf(Song song) => SyncSongKeyModel.keyOf(author: song.author, name: song.name);

  static String _syncRecordingId(SyncRecordingModel recording) => recording.id;

  static String _sessionId(PracticeSession session) => session.id;
}
