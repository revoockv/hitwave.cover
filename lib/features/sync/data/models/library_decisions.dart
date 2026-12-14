import 'sync_plan_model.dart';

/// What the choices did here, ask of the other device and leave out.
final class LibraryDecisions {
  /// What the other device must do.
  final SyncPlanModel plan;

  /// Songs (by key) of the other device not to take here.
  final Set<String> skipSongs = <String>{};

  /// Covers (by id) of the other device not to take here.
  final Set<String> skipCovers = <String>{};

  /// Practice sessions (by id) of the other device not to take here.
  final Set<String> skipSessions = <String>{};

  /// Whether the openings of songs of the other device are not taken here.
  bool skipOpened = false;

  /// Whether the playbacks of covers of the other device are not taken here.
  bool skipPlayed = false;

  /// Songs (by key) of this device not to send.
  final Set<String> skipSongsThere = <String>{};

  /// Covers (by id) of this device not to send.
  final Set<String> skipCoversThere = <String>{};

  /// Practice sessions (by id) of this device not to send.
  final Set<String> skipSessionsThere = <String>{};

  /// Whether the openings of songs of this device are not sent.
  bool skipOpenedThere = false;

  /// Whether the playbacks of covers of this device are not sent.
  bool skipPlayedThere = false;

  /// Songs and covers deleted here.
  int deletedHere = 0;

  /// Songs updated here.
  int updatedHere = 0;

  /// Creates the decisions.
  LibraryDecisions({required this.plan});
}
