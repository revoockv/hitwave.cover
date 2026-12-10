import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';

/// One setting of the vocal chain: its name, its value with the unit, a slider and a hint.
///
/// A value the user changed from the preset is shown in the accent color with [changedLabel].
final class EnhanceControlSliderWidget extends StatelessWidget {
  static const String _separator = ' · ';

  /// The name of the setting.
  final String labelText;

  /// What it does, or `null`.
  final String? hintText;

  /// The value with its unit.
  final String valueText;

  /// Marks a changed value.
  final String changedLabel;

  /// The value.
  final double value;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Number of steps between [min] and [max].
  final int divisions;

  /// Whether the value differs from the preset.
  final bool isChanged;

  /// Called while the slider moves.
  final ValueChanged<double> onChanged;

  /// Called when the finger is lifted.
  final ValueChanged<double> onChangeEnd;

  /// Creates the slider.
  const EnhanceControlSliderWidget({
    required this.labelText,
    required this.hintText,
    required this.valueText,
    required this.changedLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.isChanged,
    required this.onChanged,
    required this.onChangeEnd,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? valueStyle = isChanged
        ? theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600)
        : theme.textTheme.bodyMedium;
    final String? hint = hintText;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMedium, vertical: AppTheme.spacingTiny),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(labelText, style: theme.textTheme.bodyLarge)),
              const SizedBox(width: AppTheme.spacingSmall),
              Text(isChanged ? '$valueText$_separator$changedLabel' : valueText, style: valueStyle),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: valueText,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
          if (hint != null) Text(hint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
