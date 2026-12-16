import 'sync_change.dart';

/// The parts of a synchronisation that are ticked or unticked as a whole, in the order they are shown.
enum SyncCategory {
  /// Songs.
  songs(<SyncSubject>{SyncSubject.song}),

  /// Covers of songs both devices have.
  covers(<SyncSubject>{SyncSubject.cover}),

  /// Practice statistics.
  practice(<SyncSubject>{SyncSubject.practice}),

  /// Recently opened songs and recently played covers.
  history(<SyncSubject>{SyncSubject.songsOpened, SyncSubject.coversPlayed});

  final Set<SyncSubject> _subjects;

  /// Creates a category of the changes about these subjects.
  const SyncCategory(this._subjects);

  /// Whether [change] belongs here.
  bool contains(SyncChange change) => _subjects.contains(change.subject);
}
