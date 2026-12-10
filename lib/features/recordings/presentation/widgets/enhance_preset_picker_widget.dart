import 'package:flutter/material.dart';

import '../../../vocal_enhance/domain/entities/enhance_preset.dart';

/// The presets of the vocal chain as radio buttons with what each does; [selected] is marked.
final class EnhancePresetPickerWidget extends StatelessWidget {
  /// The preset now.
  final EnhancePreset selected;

  /// The name of a preset.
  final String Function(EnhancePreset preset) labelOf;

  /// What a preset does.
  final String Function(EnhancePreset preset) hintOf;

  /// Called with the preset the user picked.
  final ValueChanged<EnhancePreset> onSelected;

  /// Creates the picker.
  const EnhancePresetPickerWidget({
    required this.selected,
    required this.labelOf,
    required this.hintOf,
    required this.onSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return RadioGroup<EnhancePreset>(
      groupValue: selected,
      onChanged: _onChanged,
      child: Column(
        children: <Widget>[
          for (final EnhancePreset preset in EnhancePreset.values)
            RadioListTile<EnhancePreset>(value: preset, title: Text(labelOf(preset)), subtitle: Text(hintOf(preset))),
        ],
      ),
    );
  }

  void _onChanged(EnhancePreset? preset) {
    if (preset != null) onSelected(preset);
  }
}
