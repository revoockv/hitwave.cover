import '../../domain/entities/storage_usage.dart';

/// What the browser says about its storage.
final class StorageEstimateModel {
  /// The bytes taken by the app.
  final int usedBytes;

  /// The bytes the browser gives the app; `null` when it does not say.
  final int? quotaBytes;

  /// Whether the browser keeps the data when the device runs out of space.
  final bool isKept;

  /// Creates a [StorageEstimateModel].
  const StorageEstimateModel({required this.usedBytes, required this.quotaBytes, required this.isKept});

  /// The entity; an unknown quota becomes [guessedQuota].
  StorageUsage toEntity({required int guessedQuota}) => StorageUsage(
    usedBytes: usedBytes,
    quotaBytes: quotaBytes ?? guessedQuota,
    isQuotaGuessed: quotaBytes == null,
    isKept: isKept,
  );
}
