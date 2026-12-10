import 'enhance_preset.dart';
import 'enhance_setting.dart';

/// How takes are enhanced: a [preset] and the [changes] the user made on top of it.
final class EnhanceOptions {
  /// The first-start options: the natural preset, nothing changed.
  static const EnhanceOptions initial = EnhanceOptions(
    preset: EnhancePreset.natural,
    changes: <EnhanceSetting>[],
    presetValues: <EnhanceSetting>[],
  );

  /// The preset the chain starts from.
  final EnhancePreset preset;

  /// The settings the user changed, by their engine names; everything else is the preset's.
  final List<EnhanceSetting> changes;

  /// Every setting of [preset] as the engine defines it (empty where the engine does not run).
  final List<EnhanceSetting> presetValues;

  /// Creates [EnhanceOptions].
  const EnhanceOptions({required this.preset, required this.changes, required this.presetValues});

  /// Whether nothing differs from the natural preset.
  bool get isDefault => preset == initial.preset && changes.isEmpty;

  /// The value [name] is applied with: the change, else the preset's; `null` when unknown.
  double? valueOf(String name) => _find(changes, name) ?? _find(presetValues, name);

  /// The preset's own value of [name]; `null` when unknown.
  double? presetValueOf(String name) => _find(presetValues, name);

  /// Whether the user changed [name] away from the preset.
  bool isChanged(String name) => _find(changes, name) != null;

  /// A copy with [name] set to [value]; a value equal to the preset's removes the change.
  EnhanceOptions withValue(String name, double value) {
    final List<EnhanceSetting> others = <EnhanceSetting>[
      for (final EnhanceSetting change in changes)
        if (change.name != name) change,
    ];
    final bool isPresetValue = presetValueOf(name) == value;
    return copyWith(changes: <EnhanceSetting>[...others, if (!isPresetValue) EnhanceSetting(name, value)]);
  }

  /// A copy with the given fields changed.
  EnhanceOptions copyWith({EnhancePreset? preset, List<EnhanceSetting>? changes, List<EnhanceSetting>? presetValues}) =>
      EnhanceOptions(
        preset: preset ?? this.preset,
        changes: changes ?? this.changes,
        presetValues: presetValues ?? this.presetValues,
      );

  static double? _find(List<EnhanceSetting> settings, String name) {
    for (final EnhanceSetting setting in settings) {
      if (setting.name == name) return setting.value;
    }
    return null;
  }
}
