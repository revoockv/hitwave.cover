import 'package:flutter/material.dart';

/// Plays one version of the test clip, or stops it while it plays.
final class EnhanceSamplePlayButtonWidget extends StatelessWidget {
  static const String _separator = ' · ';

  /// The name of the version.
  final String label;

  /// Added to [label] while it plays.
  final String stopLabel;

  /// Whether this version plays now.
  final bool isPlaying;

  /// Whether the button can be pressed.
  final bool isEnabled;

  /// Called to play this version.
  final VoidCallback onPlayPressed;

  /// Called to stop.
  final VoidCallback onStopPressed;

  /// Creates the button.
  const EnhanceSamplePlayButtonWidget({
    required this.label,
    required this.stopLabel,
    required this.isPlaying,
    required this.isEnabled,
    required this.onPlayPressed,
    required this.onStopPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: isEnabled ? (isPlaying ? onStopPressed : onPlayPressed) : null,
      icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow),
      label: Text(isPlaying ? '$label$_separator$stopLabel' : label),
    );
  }
}
