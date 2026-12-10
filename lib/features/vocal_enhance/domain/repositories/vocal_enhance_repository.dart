import 'package:flutter/foundation.dart' show ValueListenable;

import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_options.dart';
import '../entities/enhance_preset.dart';
import '../entities/enhance_progress.dart';
import '../entities/enhance_report.dart';
import '../entities/recording_analysis.dart';
import '../entities/vocal_enhance_failure.dart';
import '../entities/enhance_setting.dart';

/// Measures recordings and turns raw vocal takes into cleaned, mastered WAV files.
///
/// The work runs in the audio engine on the device, off the UI thread.
abstract interface class VocalEnhanceRepository {
  /// The step of the running enhancement, or `null` when nothing runs.
  ValueListenable<EnhanceProgress?> watchProgress();

  /// How takes are enhanced: the preset, the user's changes and the preset's own values.
  ValueListenable<EnhanceOptions> watchOptions();

  /// Stores [options] (their preset and changes) for the next enhancements; the preset values
  /// are filled in again from the engine.
  Future<Result<void, VocalEnhanceFailure>> saveOptions(EnhanceOptions options);

  /// Measures the WAV file at [path].
  Future<Result<RecordingAnalysis, VocalEnhanceFailure>> analyzeRecording(String path);

  /// Processes [inputPath] with [preset] plus [settings] (single engine settings on top) and
  /// writes a 24-bit WAV file to [outputPath].
  ///
  /// [roomToneSeconds] is how long the take starts with room tone only; `null` lets the engine
  /// learn the noise from the quietest parts. [trimSilence] cuts the silence before the first
  /// and after the last sung note of the enhanced file (the raw take stays whole).
  Future<Result<EnhanceReport, VocalEnhanceFailure>> enhanceRecording({
    required String inputPath,
    required String outputPath,
    required EnhancePreset preset,
    required double? roomToneSeconds,
    required bool trimSilence,
    required List<EnhanceSetting> settings,
  });
}
