import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';
import '../../domain/entities/recording_version.dart';
import 'enhance_sample_play_button_widget.dart';

/// Texts of [EnhanceSamplePlayerWidget].
final class EnhanceSamplePlayerTexts {
  /// Title of the card.
  final String titleText;

  /// What the clip is.
  final String hintText;

  /// Button that plays the raw clip.
  final String originalLabel;

  /// Button that plays the enhanced clip.
  final String enhancedLabel;

  /// Tooltip of the button that stops.
  final String stopLabel;

  /// Shown while the clip is enhanced.
  final String preparingText;

  /// Creates the texts.
  const EnhanceSamplePlayerTexts({
    required this.titleText,
    required this.hintText,
    required this.originalLabel,
    required this.enhancedLabel,
    required this.stopLabel,
    required this.preparingText,
  });
}

/// The test clip: play it as it is or enhanced, to hear what the settings do.
final class EnhanceSamplePlayerWidget extends StatelessWidget {
  /// The texts.
  final EnhanceSamplePlayerTexts texts;

  /// The version playing now, or `null`.
  final RecordingVersion? playingVersion;

  /// Whether the clip is being enhanced.
  final bool isPreparing;

  /// Called to play [RecordingVersion.original] or [RecordingVersion.enhanced].
  final ValueChanged<RecordingVersion> onPlayPressed;

  /// Called to stop.
  final VoidCallback onStopPressed;

  /// Creates the player.
  const EnhanceSamplePlayerWidget({
    required this.texts,
    required this.playingVersion,
    required this.isPreparing,
    required this.onPlayPressed,
    required this.onStopPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(AppTheme.spacingMedium),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(texts.titleText, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppTheme.spacingTiny),
            Text(texts.hintText, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppTheme.spacingMedium),
            Wrap(
              spacing: AppTheme.spacingSmall,
              runSpacing: AppTheme.spacingSmall,
              children: <Widget>[
                for (final RecordingVersion version in RecordingVersion.values)
                  EnhanceSamplePlayButtonWidget(
                    label: version == RecordingVersion.original ? texts.originalLabel : texts.enhancedLabel,
                    stopLabel: texts.stopLabel,
                    isPlaying: playingVersion == version,
                    isEnabled: !isPreparing,
                    onPlayPressed: () => onPlayPressed(version),
                    onStopPressed: onStopPressed,
                  ),
              ],
            ),
            if (isPreparing) ...<Widget>[
              const SizedBox(height: AppTheme.spacingSmall),
              Text(texts.preparingText, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppTheme.spacingTiny),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
