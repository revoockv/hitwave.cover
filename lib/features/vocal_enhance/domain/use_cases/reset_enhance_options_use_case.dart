import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_options.dart';
import '../entities/vocal_enhance_failure.dart';
import '../repositories/vocal_enhance_repository.dart';

/// Use case that brings the enhancement back to the natural preset with nothing changed.
final class ResetEnhanceOptionsUseCase {
  final VocalEnhanceRepository _repository;

  /// Creates a [ResetEnhanceOptionsUseCase].
  ResetEnhanceOptionsUseCase(this._repository);

  /// Forgets every change and the chosen preset.
  Future<Result<void, VocalEnhanceFailure>> call() async {
    return _repository.saveOptions(EnhanceOptions.initial);
  }
}
