import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../domain/entities/enhance_sample.dart';
import '../../domain/entities/playback_state.dart';
import '../../domain/entities/recording_version.dart';
import '../di/recordings_getters.dart';
import '../widgets/enhance_sample_player_widget.dart';

/// The test clip player: selects which version of the clip plays and whether it is being enhanced.
final class EnhanceSamplePlayerWrapper extends WatchingWidget {
  /// The texts.
  final EnhanceSamplePlayerTexts texts;

  /// Called to play a version of the clip.
  final ValueChanged<RecordingVersion> onPlayPressed;

  /// Called to stop.
  final VoidCallback onStopPressed;

  /// Creates the wrapper.
  const EnhanceSamplePlayerWrapper({
    required this.texts,
    required this.onPlayPressed,
    required this.onStopPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final RecordingVersion? playingVersion = watchPropertyValue(_playingVersionOf, target: watchPlaybackUseCase());
    final bool isPreparing = watch(watchEnhanceSamplePreparingUseCase()).value;
    return EnhanceSamplePlayerWidget(
      texts: texts,
      playingVersion: playingVersion,
      isPreparing: isPreparing,
      onPlayPressed: onPlayPressed,
      onStopPressed: onStopPressed,
    );
  }

  /// The version of the clip that plays, or `null` when the clip is not playing.
  static RecordingVersion? _playingVersionOf(ValueListenable<PlaybackState> playback) {
    final PlaybackState state = playback.value;
    return state.recordingId == EnhanceSample.id && state.isPlaying ? state.version : null;
  }
}
