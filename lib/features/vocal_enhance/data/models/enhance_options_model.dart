import '../../domain/entities/enhance_options.dart';
import '../../domain/entities/enhance_preset.dart';
import '../../domain/entities/enhance_setting.dart';

/// The enhancement options as stored in Hive: the preset by name and the changes by engine name.
final class EnhanceOptionsModel {
  static const String _presetField = 'preset';
  static const String _changesField = 'changes';

  /// Name of the [EnhancePreset].
  final String preset;

  /// The changed settings: engine name → value.
  final Map<String, double> changes;

  /// Creates an [EnhanceOptionsModel].
  const EnhanceOptionsModel({required this.preset, required this.changes});

  /// Reads what Hive returned: `null` when nothing (or no map) was stored.
  static EnhanceOptionsModel? fromStored(Object? value) =>
      value is Map<dynamic, dynamic> ? EnhanceOptionsModel.fromMap(value) : null;

  /// Reads a stored map; anything that is not a number is skipped.
  factory EnhanceOptionsModel.fromMap(Map<dynamic, dynamic> map) {
    final Object? changes = map[_changesField];
    return EnhanceOptionsModel(
      preset: map[_presetField] as String? ?? EnhanceOptions.initial.preset.name,
      changes: <String, double>{
        if (changes is Map<dynamic, dynamic>)
          for (final MapEntry<dynamic, dynamic> entry in changes.entries)
            if (entry.key is String && entry.value is num) entry.key as String: (entry.value as num).toDouble(),
      },
    );
  }

  /// The model of [options].
  factory EnhanceOptionsModel.fromEntity(EnhanceOptions options) => EnhanceOptionsModel(
    preset: options.preset.name,
    changes: <String, double>{for (final EnhanceSetting change in options.changes) change.name: change.value},
  );

  /// The map to store.
  Map<String, dynamic> toMap() => <String, dynamic>{_presetField: preset, _changesField: changes};

  /// The options with [presetValues]; an unknown preset is the natural one.
  EnhanceOptions toEntity({required List<EnhanceSetting> presetValues}) => EnhanceOptions(
    preset: EnhancePreset.values.asNameMap()[preset] ?? EnhanceOptions.initial.preset,
    changes: <EnhanceSetting>[
      for (final MapEntry<String, double> entry in changes.entries) EnhanceSetting(entry.key, entry.value),
    ],
    presetValues: presetValues,
  );
}
