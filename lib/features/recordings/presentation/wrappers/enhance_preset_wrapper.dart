import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../vocal_enhance/domain/entities/enhance_options.dart';
import '../../../vocal_enhance/domain/entities/enhance_preset.dart';
import '../../../vocal_enhance/presentation/di/vocal_enhance_getters.dart';
import '../widgets/enhance_preset_picker_widget.dart';

/// The preset picker: selects only the chosen preset.
final class EnhancePresetWrapper extends WatchingWidget {
  /// The name of a preset.
  final String Function(EnhancePreset preset) labelOf;

  /// What a preset does.
  final String Function(EnhancePreset preset) hintOf;

  /// Called with the preset the user picked.
  final ValueChanged<EnhancePreset> onSelected;

  /// Creates the wrapper.
  const EnhancePresetWrapper({required this.labelOf, required this.hintOf, required this.onSelected, super.key});

  @override
  Widget build(BuildContext context) {
    final EnhancePreset selected = watchPropertyValue(
      (ValueListenable<EnhanceOptions> options) => options.value.preset,
      target: watchEnhanceOptionsUseCase(),
    );
    return EnhancePresetPickerWidget(selected: selected, labelOf: labelOf, hintOf: hintOf, onSelected: onSelected);
  }
}
