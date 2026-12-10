import 'package:flutter/foundation.dart' show ValueListenable;

import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_sample.dart';
import '../entities/recordings_failure.dart';

/// The test clip of the enhancement settings, enhanced with the settings of the moment.
abstract interface class EnhanceSampleRepository {
  /// Whether the clip is being enhanced now.
  ValueListenable<bool> watchPreparing();

  /// The clip, ready to play: with [enhanced], enhanced with the current settings (made again
  /// only when they changed since the last time); without it, only the raw clip.
  Future<Result<EnhanceSample, RecordingsFailure>> prepare({required bool enhanced});
}
