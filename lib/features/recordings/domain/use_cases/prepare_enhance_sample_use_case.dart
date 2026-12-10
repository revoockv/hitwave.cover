import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_sample.dart';
import '../entities/recordings_failure.dart';
import '../repositories/enhance_sample_repository.dart';

/// Use case that readies the test clip of the enhancement settings.
final class PrepareEnhanceSampleUseCase {
  final EnhanceSampleRepository _repository;

  /// Creates a [PrepareEnhanceSampleUseCase].
  PrepareEnhanceSampleUseCase(this._repository);

  /// The clip; with [enhanced], enhanced with the current settings.
  Future<Result<EnhanceSample, RecordingsFailure>> call({required bool enhanced}) async {
    return _repository.prepare(enhanced: enhanced);
  }
}
