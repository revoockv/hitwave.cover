import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../vocal_enhance/domain/entities/enhance_control.dart';
import '../../../vocal_enhance/domain/entities/enhance_options.dart';
import '../../../vocal_enhance/domain/entities/enhance_setting.dart';
import '../../../vocal_enhance/presentation/di/vocal_enhance_getters.dart';
import '../../../vocal_enhance/presentation/l10n/vocal_enhance_texts.dart';
import '../widgets/enhance_control_slider_widget.dart';

/// One setting of the vocal chain: selects its stored value, whether it is changed and its value
/// while dragged, so moving one slider rebuilds only that slider.
final class EnhanceControlWrapper extends WatchingWidget {
  /// The setting.
  final EnhanceControl control;

  /// The setting under the finger.
  final ValueListenable<EnhanceSetting?> draftSetting;

  /// The name of the setting.
  final String labelText;

  /// What it does, or `null`.
  final String? hintText;

  /// Marks a changed value.
  final String changedLabel;

  /// Called while the slider moves.
  final void Function(EnhanceControl control, double value) onChanged;

  /// Called when the finger is lifted.
  final void Function(EnhanceControl control, double value) onChangeEnd;

  /// Creates the wrapper.
  const EnhanceControlWrapper({
    required this.control,
    required this.draftSetting,
    required this.labelText,
    required this.hintText,
    required this.changedLabel,
    required this.onChanged,
    required this.onChangeEnd,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String name = control.settingName;
    final double? stored = watchPropertyValue(
      (ValueListenable<EnhanceOptions> options) => options.value.valueOf(name),
      target: watchEnhanceOptionsUseCase(),
    );
    final bool isChanged = watchPropertyValue(
      (ValueListenable<EnhanceOptions> options) => options.value.isChanged(name),
      target: watchEnhanceOptionsUseCase(),
    );
    final double? dragged = watchPropertyValue(
      (ValueListenable<EnhanceSetting?> draft) => draft.value?.name == name ? draft.value?.value : null,
      target: draftSetting,
    );
    final double value = dragged ?? stored ?? control.min;
    return EnhanceControlSliderWidget(
      labelText: labelText,
      hintText: hintText,
      valueText: control.valueText(value),
      changedLabel: changedLabel,
      value: value,
      min: control.min,
      max: control.max,
      divisions: ((control.max - control.min) / control.step).round(),
      isChanged: isChanged,
      onChanged: (double value) => onChanged(control, value),
      onChangeEnd: (double value) => onChangeEnd(control, value),
    );
  }
}
