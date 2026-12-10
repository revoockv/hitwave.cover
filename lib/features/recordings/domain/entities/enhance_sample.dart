/// The test clip of the enhancement settings: a short noisy voice and, once made, its enhanced
/// version with the current settings.
final class EnhanceSample {
  /// The id the player shows for the clip (no take has it).
  static const String id = 'enhance-sample';

  /// The raw clip.
  final String rawPath;

  /// The enhanced clip, or `null` when it was not made yet.
  final String? enhancedPath;

  /// Where the enhanced clip starts in the raw one, in seconds.
  final double keptFromSeconds;

  /// Where the enhanced clip ends in the raw one, in seconds; `null` = the end.
  final double? keptToSeconds;

  /// Creates an [EnhanceSample].
  const EnhanceSample({
    required this.rawPath,
    required this.enhancedPath,
    this.keptFromSeconds = 0,
    this.keptToSeconds,
  });
}
