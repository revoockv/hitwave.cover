import '../../../song/domain/entities/song.dart';
import '../../domain/entities/song_difference.dart';
import '../../domain/entities/sync_change.dart';

/// A change with what is needed to make it.
final class LibraryChange {
  /// What the user sees and chooses.
  final SyncChange change;

  /// The song (of this device, or of the other one when it is missing here).
  final Song? song;

  /// The other device's version of a song that is updated here.
  final Song? otherSong;

  /// The key (artist and name) of the song of a song change.
  final String? songKey;

  /// The cover of a cover change.
  final String? coverId;

  /// The practice sessions of a practice change.
  final Set<String> sessionIds;

  /// Creates a [LibraryChange].
  const LibraryChange({
    required this.change,
    this.song,
    this.otherSong,
    this.songKey,
    this.coverId,
    this.sessionIds = const <String>{},
  });

  /// Id of the change.
  String get id => change.id;

  /// This change with these details.
  LibraryChange withChange({
    DateTime? deletedAt,
    Set<SongDifference> differences = const <SongDifference>{},
    int count = 0,
    bool restores = false,
    String? excludes,
    bool chosenFirst = true,
  }) => LibraryChange(
    change: SyncChange(
      id: change.id,
      kind: change.kind,
      direction: change.direction,
      subject: change.subject,
      songTitle: change.songTitle,
      coverRecordedAt: change.coverRecordedAt,
      deletedAt: deletedAt,
      differences: differences,
      count: count,
      restores: restores,
      excludes: excludes,
      chosenFirst: chosenFirst,
    ),
    song: song,
    otherSong: otherSong,
    songKey: songKey,
    coverId: coverId,
  );

  /// This change as a file offers it. What the file has is ticked, also when it was deleted here; what would delete or
  /// replace something of this device is not: the file may be older than the library.
  LibraryChange fromFile() => LibraryChange(
    change: change.withChosenFirst(change.kind == SyncChangeKind.add),
    song: song,
    otherSong: otherSong,
    songKey: songKey,
    coverId: coverId,
    sessionIds: sessionIds,
  );
}
