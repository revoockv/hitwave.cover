/// How much of the space the browser gives the app is taken.
final class StorageUsage {
  /// The share of the space after which the user is warned.
  static const double nearlyFullShare = 0.8;

  /// The bytes taken by the app.
  final int usedBytes;

  /// The bytes the browser gives the app.
  final int quotaBytes;

  /// Whether [quotaBytes] is a guess, because the browser does not tell it (iPhones before iOS 17 give about 1 GB).
  final bool isQuotaGuessed;

  /// Whether the browser promised not to delete the data when the device runs out of space.
  final bool isKept;

  /// Creates a [StorageUsage].
  const StorageUsage({
    required this.usedBytes,
    required this.quotaBytes,
    required this.isQuotaGuessed,
    required this.isKept,
  });

  /// The taken share of the space, from 0 to 1.
  double get share => quotaBytes <= 0 ? 1 : (usedBytes / quotaBytes).clamp(0, 1);

  /// Whether so little space is left that new takes may not be saved.
  bool get isNearlyFull => share >= nearlyFullShare;
}
