import '../../../../core/domain/entities/result.dart';
import '../entities/enhance_control.dart';
import '../entities/enhance_options.dart';
import '../entities/enhance_setting.dart';
import '../entities/vocal_enhance_failure.dart';
import '../repositories/vocal_enhance_repository.dart';

/// Use case that stores how takes are enhanced from now on.
final class SaveEnhanceOptionsUseCase {
  final VocalEnhanceRepository _repository;

  /// Creates a [SaveEnhanceOptionsUseCase].
  SaveEnhanceOptionsUseCase(this._repository);

  /// Stores [options]; a change of a known control is kept inside its range and on its step.
  Future<Result<void, VocalEnhanceFailure>> call(EnhanceOptions options) async {
    final Map<String, EnhanceControl> controls = <String, EnhanceControl>{
      for (final EnhanceControl control in EnhanceControl.values) control.settingName: control,
    };
    final List<EnhanceSetting> changes = <EnhanceSetting>[
      for (final EnhanceSetting change in options.changes)
        EnhanceSetting(change.name, controls[change.name]?.clamp(change.value) ?? change.value),
    ];
    return _repository.saveOptions(options.copyWith(changes: changes));
  }
}
