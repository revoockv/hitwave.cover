import '../../../../core/presentation/l10n/app_translations.dart';
import '../../domain/entities/enhance_control.dart';
import '../../domain/entities/enhance_preset.dart';
import '../../domain/entities/vocal_enhance_failure.dart';

/// The text of a [VocalEnhanceFailure] shown to the user.
extension VocalEnhanceFailureText on VocalEnhanceFailure {
  /// The text of this failure in the language of [t].
  String text(Translations t) => switch (this) {
    VocalEnhanceFailure.unavailable => t.vocalEnhance.failure.unavailable,
    VocalEnhanceFailure.analyze => t.vocalEnhance.failure.analyze,
    VocalEnhanceFailure.enhance => t.vocalEnhance.failure.enhance,
    VocalEnhanceFailure.samePath => t.vocalEnhance.failure.samePath,
    VocalEnhanceFailure.notWav => t.vocalEnhance.failure.notWav,
    VocalEnhanceFailure.negativeLeadIn => t.vocalEnhance.failure.negativeLeadIn,
    VocalEnhanceFailure.saveOptions => t.vocalEnhance.failure.saveOptions,
  };
}

/// The name of an [EnhancePreset] and what it does.
extension EnhancePresetText on EnhancePreset {
  /// The name of this preset in the language of [t].
  String label(Translations t) => switch (this) {
    EnhancePreset.natural => t.enhance.presets.natural.label,
    EnhancePreset.studio => t.enhance.presets.studio.label,
    EnhancePreset.loudness => t.enhance.presets.loudness.label,
    EnhancePreset.classic => t.enhance.presets.classic.label,
  };

  /// What this preset does, in the language of [t].
  String hint(Translations t) => switch (this) {
    EnhancePreset.natural => t.enhance.presets.natural.hint,
    EnhancePreset.studio => t.enhance.presets.studio.hint,
    EnhancePreset.loudness => t.enhance.presets.loudness.hint,
    EnhancePreset.classic => t.enhance.presets.classic.hint,
  };
}

/// The title of an [EnhanceStage].
extension EnhanceStageText on EnhanceStage {
  /// The title of this step of the chain in the language of [t].
  String title(Translations t) => switch (this) {
    EnhanceStage.cleanup => t.enhance.stages.cleanup,
    EnhanceStage.tone => t.enhance.stages.tone,
    EnhanceStage.deEsser => t.enhance.stages.deEsser,
    EnhanceStage.compressor => t.enhance.stages.compressor,
    EnhanceStage.expander => t.enhance.stages.expander,
    EnhanceStage.width => t.enhance.stages.width,
    EnhanceStage.loudness => t.enhance.stages.loudness,
    EnhanceStage.trim => t.enhance.stages.trim,
  };
}

/// The name, the hint and the value of an [EnhanceControl].
extension EnhanceControlText on EnhanceControl {
  static const double _kilo = 1000;
  static const double _millisecondsUntil = 1;
  static const String _decibels = ' dB';
  static const String _hertz = ' Hz';
  static const String _kilohertz = ' kHz';
  static const String _seconds = ' s';
  static const String _milliseconds = ' ms';
  static const String _ratio = ':1';
  static const String _lufs = ' LUFS';
  static const String _factor = '×';
  static const String _plus = '+';
  static const String _minus = '−';
  static const String _hyphen = '-';
  static const String _point = '.';
  static final RegExp _trailingZeros = RegExp(r'\.?0+$');
  static const String _empty = '';

  /// The name of this control in the language of [t].
  String label(Translations t) => switch (this) {
    EnhanceControl.noiseReduction => t.enhance.controls.noiseReduction,
    EnhanceControl.clarity => t.enhance.controls.clarity,
    EnhanceControl.brightness => t.enhance.controls.brightness,
    EnhanceControl.boom => t.enhance.controls.boom,
    EnhanceControl.sibilance => t.enhance.controls.sibilance,
    EnhanceControl.evenness => t.enhance.controls.evenness,
    EnhanceControl.loudness => t.enhance.controls.loudness,
    EnhanceControl.highPass => t.enhance.controls.highPass,
    EnhanceControl.noiseSensitivity => t.enhance.controls.noiseSensitivity,
    EnhanceControl.noiseTransition => t.enhance.controls.noiseTransition,
    EnhanceControl.toneMaxBoost => t.enhance.controls.toneMaxBoost,
    EnhanceControl.toneMaxCut => t.enhance.controls.toneMaxCut,
    EnhanceControl.toneNoBoostBelow => t.enhance.controls.toneNoBoostBelow,
    EnhanceControl.boomFrequency => t.enhance.controls.boomFrequency,
    EnhanceControl.clarityFrequency => t.enhance.controls.clarityFrequency,
    EnhanceControl.brightnessFrequency => t.enhance.controls.brightnessFrequency,
    EnhanceControl.deEssLow => t.enhance.controls.deEssLow,
    EnhanceControl.deEssHigh => t.enhance.controls.deEssHigh,
    EnhanceControl.deEssAboveVoice => t.enhance.controls.deEssAboveVoice,
    EnhanceControl.deEssAttack => t.enhance.controls.deEssAttack,
    EnhanceControl.deEssRelease => t.enhance.controls.deEssRelease,
    EnhanceControl.compressionThreshold => t.enhance.controls.compressionThreshold,
    EnhanceControl.compressionAttack => t.enhance.controls.compressionAttack,
    EnhanceControl.compressionRelease => t.enhance.controls.compressionRelease,
    EnhanceControl.compressionKnee => t.enhance.controls.compressionKnee,
    EnhanceControl.expanderRatio => t.enhance.controls.expanderRatio,
    EnhanceControl.expanderBelow => t.enhance.controls.expanderBelow,
    EnhanceControl.expanderFloor => t.enhance.controls.expanderFloor,
    EnhanceControl.expanderOpen => t.enhance.controls.expanderOpen,
    EnhanceControl.expanderClose => t.enhance.controls.expanderClose,
    EnhanceControl.monoWidth => t.enhance.controls.monoWidth,
    EnhanceControl.monoWidthLow => t.enhance.controls.monoWidthLow,
    EnhanceControl.monoWidthHigh => t.enhance.controls.monoWidthHigh,
    EnhanceControl.maxGain => t.enhance.controls.maxGain,
    EnhanceControl.truePeak => t.enhance.controls.truePeak,
    EnhanceControl.limiterRelease => t.enhance.controls.limiterRelease,
    EnhanceControl.limiterLookahead => t.enhance.controls.limiterLookahead,
    EnhanceControl.limiterMakeupMax => t.enhance.controls.limiterMakeupMax,
    EnhanceControl.trimPadding => t.enhance.controls.trimPadding,
    EnhanceControl.trimAboveNoise => t.enhance.controls.trimAboveNoise,
    EnhanceControl.trimBelowLoud => t.enhance.controls.trimBelowLoud,
    EnhanceControl.trimSilenceBelowLoud => t.enhance.controls.trimSilenceBelowLoud,
    EnhanceControl.trimFade => t.enhance.controls.trimFade,
  };

  /// What this control does in plain words; only the simple controls have one.
  String? hint(Translations t) => switch (this) {
    EnhanceControl.noiseReduction => t.enhance.hints.noiseReduction,
    EnhanceControl.clarity => t.enhance.hints.clarity,
    EnhanceControl.brightness => t.enhance.hints.brightness,
    EnhanceControl.boom => t.enhance.hints.boom,
    EnhanceControl.sibilance => t.enhance.hints.sibilance,
    EnhanceControl.evenness => t.enhance.hints.evenness,
    EnhanceControl.loudness => t.enhance.hints.loudness,
    _ => null,
  };

  /// [value] with its unit, as the slider shows it (`+3.5 dB`, `250 Hz`, `10.5 kHz`, `15 ms`, `2.5:1`).
  String valueText(double value) => switch (unit) {
    // A plus only where the value can also be negative: a cut or a boost, not an amount.
    EnhanceUnit.decibels => '${value > 0 && min < 0 ? _plus : _empty}${_number(value, 1)}$_decibels',
    EnhanceUnit.hertz => value >= _kilo ? '${_number(value / _kilo, 1)}$_kilohertz' : '${_number(value, 0)}$_hertz',
    EnhanceUnit.seconds =>
      value < _millisecondsUntil ? '${_number(value * _kilo, 1)}$_milliseconds' : '${_number(value, 2)}$_seconds',
    EnhanceUnit.ratio => '${_number(value, 1)}$_ratio',
    EnhanceUnit.lufs => '${_number(value, 1)}$_lufs',
    EnhanceUnit.factor => '${_number(value, 1)}$_factor',
  };

  /// [value] with at most [digits] decimals, no trailing zeros, a real minus sign.
  static String _number(double value, int digits) {
    String text = value.toStringAsFixed(digits);
    if (text.contains(_point)) text = text.replaceFirst(_trailingZeros, _empty);
    return text.replaceFirst(_hyphen, _minus);
  }
}
