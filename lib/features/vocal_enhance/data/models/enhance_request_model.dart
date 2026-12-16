import 'dart:convert';

/// What the audio worker needs to enhance a take.
final class EnhanceRequestModel {
  static const String _inputKey = 'input';
  static const String _outputKey = 'output';
  static const String _presetKey = 'preset';
  static const String _settingsKey = 'settings';

  /// The raw recording.
  final String inputPath;

  /// Where the enhanced WAV file goes.
  final String outputPath;

  /// The engine's name of the preset.
  final String preset;

  /// The settings changed by the user, by their engine names.
  final Map<String, double> settings;

  /// Creates an [EnhanceRequestModel].
  const EnhanceRequestModel({
    required this.inputPath,
    required this.outputPath,
    required this.preset,
    required this.settings,
  });

  /// Reads the arguments of the request.
  factory EnhanceRequestModel.fromJson(Map<String, dynamic> json) => EnhanceRequestModel(
    inputPath: json[_inputKey] as String,
    outputPath: json[_outputKey] as String,
    preset: json[_presetKey] as String,
    settings: <String, double>{
      for (final MapEntry<String, dynamic> entry in (json[_settingsKey] as Map<String, dynamic>).entries)
        entry.key: (entry.value as num).toDouble(),
    },
  );

  /// Reads the request as JSON text.
  factory EnhanceRequestModel.fromJsonText(String text) =>
      EnhanceRequestModel.fromJson(jsonDecode(text) as Map<String, dynamic>);

  /// The request as JSON text.
  String toJsonText() => jsonEncode(toJson());

  /// The arguments of the request.
  Map<String, dynamic> toJson() => <String, dynamic>{
    _inputKey: inputPath,
    _outputKey: outputPath,
    _presetKey: preset,
    _settingsKey: settings,
  };
}
