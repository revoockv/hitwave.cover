import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_sample.dart';
import '../entities/recording_version.dart';
import '../entities/recordings_failure.dart';
import '../repositories/playback_repository.dart';

/// Use case that plays the test clip of the enhancement settings.
final class PlayEnhanceSampleUseCase {
  final PlaybackRepository _repository;

  /// Creates a [PlayEnhanceSampleUseCase].
  PlayEnhanceSampleUseCase(this._repository);

  /// Plays [version] of [sample] from the start.
  Future<Result<void, RecordingsFailure>> call({
    required EnhanceSample sample,
    required RecordingVersion version,
  }) async {
    return _repository.playSample(sample: sample, version: version);
  }
}
