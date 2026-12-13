/// The auto-scroll speed of the lyrics in logical pixels per second: its limits and the form it is kept in.
///
/// The app works in pixels per second. The device, the backups and the sync keep the number of the first versions, a
/// part of [_storedUnit] (0.5 is about 10 px/s), so songs saved earlier keep their pace and an older version of the app
/// still reads a new backup and syncs with this one.
abstract final class ScrollSpeed {
  /// Lowest speed: the lyrics always move.
  static const double min = 1;

  /// Highest speed, twice that of the first versions.
  static const double max = 40;

  /// Speed of a song that has none saved.
  static const double initial = 10;

  /// Pixels per second of a stored 1.0: the first versions moved the lyrics by 0.3125 px every 16 ms.
  static const double _storedUnit = 0.3125 * 1000 / 16;

  /// The [stored] number in whole pixels per second, or `null` when none was saved.
  static double? fromStored(double? stored) =>
      stored == null ? null : (stored * _storedUnit).roundToDouble().clamp(min, max);

  /// The number to store for [speed] in pixels per second.
  static double? toStored(double? speed) => speed == null ? null : speed / _storedUnit;
}
