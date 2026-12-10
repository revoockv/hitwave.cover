/// The unit a control's value is in.
enum EnhanceUnit {
  /// Decibels.
  decibels,

  /// Hertz.
  hertz,

  /// Seconds.
  seconds,

  /// A compression or expansion ratio (2 = 2:1).
  ratio,

  /// Integrated loudness in LUFS.
  lufs,

  /// A plain factor (×).
  factor,
}

/// The step of the vocal chain a control belongs to, in the order the chain runs.
enum EnhanceStage {
  /// Rumble filter, noise reduction and the automatic tone balance.
  cleanup,

  /// The equaliser: boom, presence and air.
  tone,

  /// Softening of the "s" and "sh" sounds.
  deEsser,

  /// Evening out the loud and the quiet parts.
  compressor,

  /// Keeping the pauses quiet.
  expander,

  /// Turning a mono take into stereo.
  width,

  /// The final loudness and the limiter.
  loudness,

  /// Cutting the silence before and after the singing.
  trim,
}

/// A setting of the vocal chain the user can change, by its engine name, with the range that
/// makes sense for a voice.
///
/// The first seven are the simple ones every user sees; the rest are behind "Advanced".
enum EnhanceControl {
  /// How much the noise between the notes is lowered.
  noiseReduction(
    EnhanceSettingName.noiseReduction,
    EnhanceStage.cleanup,
    EnhanceUnit.decibels,
    EnhanceRange.noiseReduction,
    isSimple: true,
  ),

  /// Presence boost that makes the words clearer.
  clarity(EnhanceSettingName.clarity, EnhanceStage.tone, EnhanceUnit.decibels, EnhanceRange.clarity, isSimple: true),

  /// High shelf that adds air and sparkle.
  brightness(
    EnhanceSettingName.brightness,
    EnhanceStage.tone,
    EnhanceUnit.decibels,
    EnhanceRange.brightness,
    isSimple: true,
  ),

  /// Low-mid band: negative removes boominess, positive adds body.
  boom(EnhanceSettingName.boom, EnhanceStage.tone, EnhanceUnit.decibels, EnhanceRange.boom, isSimple: true),

  /// Softening of the "s" and "sh" sounds.
  sibilance(
    EnhanceSettingName.sibilance,
    EnhanceStage.deEsser,
    EnhanceUnit.decibels,
    EnhanceRange.sibilance,
    isSimple: true,
  ),

  /// Compression ratio: higher evens the voice out more.
  evenness(
    EnhanceSettingName.evenness,
    EnhanceStage.compressor,
    EnhanceUnit.ratio,
    EnhanceRange.evenness,
    isSimple: true,
  ),

  /// Loudness of the result.
  loudness(EnhanceSettingName.loudness, EnhanceStage.loudness, EnhanceUnit.lufs, EnhanceRange.loudness, isSimple: true),

  /// Corner of the rumble filter (0 = off).
  highPass(EnhanceSettingName.highPass, EnhanceStage.cleanup, EnhanceUnit.hertz, EnhanceRange.highPass),

  /// Spreads above the noise median that still count as noise.
  noiseSensitivity(
    EnhanceSettingName.noiseSensitivity,
    EnhanceStage.cleanup,
    EnhanceUnit.factor,
    EnhanceRange.noiseSensitivity,
  ),

  /// Width of the soft band around the noise threshold.
  noiseTransition(
    EnhanceSettingName.noiseTransition,
    EnhanceStage.cleanup,
    EnhanceUnit.decibels,
    EnhanceRange.noiseTransition,
  ),

  /// Most the tone balance may boost a band.
  toneMaxBoost(EnhanceSettingName.toneMaxBoost, EnhanceStage.cleanup, EnhanceUnit.decibels, EnhanceRange.toneMaxBoost),

  /// Most the tone balance may cut a band.
  toneMaxCut(EnhanceSettingName.toneMaxCut, EnhanceStage.cleanup, EnhanceUnit.decibels, EnhanceRange.toneMaxCut),

  /// Under this frequency the tone balance only cuts.
  toneNoBoostBelow(
    EnhanceSettingName.toneNoBoostBelow,
    EnhanceStage.cleanup,
    EnhanceUnit.hertz,
    EnhanceRange.toneNoBoostBelow,
  ),

  /// Centre of the boom band.
  boomFrequency(EnhanceSettingName.boomFrequency, EnhanceStage.tone, EnhanceUnit.hertz, EnhanceRange.boomFrequency),

  /// Centre of the presence band.
  clarityFrequency(
    EnhanceSettingName.clarityFrequency,
    EnhanceStage.tone,
    EnhanceUnit.hertz,
    EnhanceRange.clarityFrequency,
  ),

  /// Corner of the air shelf.
  brightnessFrequency(
    EnhanceSettingName.brightnessFrequency,
    EnhanceStage.tone,
    EnhanceUnit.hertz,
    EnhanceRange.brightnessFrequency,
  ),

  /// Bottom of the band the de-esser lowers.
  deEssLow(EnhanceSettingName.deEssLow, EnhanceStage.deEsser, EnhanceUnit.hertz, EnhanceRange.deEssLow),

  /// Top of the band the de-esser lowers.
  deEssHigh(EnhanceSettingName.deEssHigh, EnhanceStage.deEsser, EnhanceUnit.hertz, EnhanceRange.deEssHigh),

  /// The de-esser acts when its band is less than this many dB under the voice.
  deEssAboveVoice(
    EnhanceSettingName.deEssAboveVoice,
    EnhanceStage.deEsser,
    EnhanceUnit.decibels,
    EnhanceRange.deEssAboveVoice,
  ),

  /// Attack time of the de-esser.
  deEssAttack(EnhanceSettingName.deEssAttack, EnhanceStage.deEsser, EnhanceUnit.seconds, EnhanceRange.deEssAttack),

  /// Release time of the de-esser.
  deEssRelease(EnhanceSettingName.deEssRelease, EnhanceStage.deEsser, EnhanceUnit.seconds, EnhanceRange.deEssRelease),

  /// Threshold of the compressor, relative to the loudness; above 0 only the peaks.
  compressionThreshold(
    EnhanceSettingName.compressionThreshold,
    EnhanceStage.compressor,
    EnhanceUnit.decibels,
    EnhanceRange.compressionThreshold,
  ),

  /// Attack time of the compressor.
  compressionAttack(
    EnhanceSettingName.compressionAttack,
    EnhanceStage.compressor,
    EnhanceUnit.seconds,
    EnhanceRange.compressionAttack,
  ),

  /// Release time of the compressor.
  compressionRelease(
    EnhanceSettingName.compressionRelease,
    EnhanceStage.compressor,
    EnhanceUnit.seconds,
    EnhanceRange.compressionRelease,
  ),

  /// Width of the soft knee of the compressor.
  compressionKnee(
    EnhanceSettingName.compressionKnee,
    EnhanceStage.compressor,
    EnhanceUnit.decibels,
    EnhanceRange.compressionKnee,
  ),

  /// Ratio of the expander that keeps the pauses quiet (1 = off).
  expanderRatio(EnhanceSettingName.expanderRatio, EnhanceStage.expander, EnhanceUnit.ratio, EnhanceRange.expanderRatio),

  /// The expander works on what is this many dB under the loudness.
  expanderBelow(
    EnhanceSettingName.expanderBelow,
    EnhanceStage.expander,
    EnhanceUnit.decibels,
    EnhanceRange.expanderBelow,
  ),

  /// Most the expander lowers anything.
  expanderFloor(
    EnhanceSettingName.expanderFloor,
    EnhanceStage.expander,
    EnhanceUnit.decibels,
    EnhanceRange.expanderFloor,
  ),

  /// Time the expander takes to open when the voice comes back.
  expanderOpen(EnhanceSettingName.expanderOpen, EnhanceStage.expander, EnhanceUnit.seconds, EnhanceRange.expanderOpen),

  /// Time the expander takes to close after a phrase.
  expanderClose(
    EnhanceSettingName.expanderClose,
    EnhanceStage.expander,
    EnhanceUnit.seconds,
    EnhanceRange.expanderClose,
  ),

  /// Level of the sides under the voice when widening a mono take.
  monoWidth(EnhanceSettingName.monoWidth, EnhanceStage.width, EnhanceUnit.decibels, EnhanceRange.monoWidth),

  /// Bottom of the band of the reflections.
  monoWidthLow(EnhanceSettingName.monoWidthLow, EnhanceStage.width, EnhanceUnit.hertz, EnhanceRange.monoWidthLow),

  /// Top of the band of the reflections.
  monoWidthHigh(EnhanceSettingName.monoWidthHigh, EnhanceStage.width, EnhanceUnit.hertz, EnhanceRange.monoWidthHigh),

  /// Most the loudness step raises a quiet take.
  maxGain(EnhanceSettingName.maxGain, EnhanceStage.loudness, EnhanceUnit.decibels, EnhanceRange.maxGain),

  /// Ceiling of the limiter.
  truePeak(EnhanceSettingName.truePeak, EnhanceStage.loudness, EnhanceUnit.decibels, EnhanceRange.truePeak),

  /// Release time of the limiter.
  limiterRelease(
    EnhanceSettingName.limiterRelease,
    EnhanceStage.loudness,
    EnhanceUnit.seconds,
    EnhanceRange.limiterRelease,
  ),

  /// How far ahead the limiter looks for a peak.
  limiterLookahead(
    EnhanceSettingName.limiterLookahead,
    EnhanceStage.loudness,
    EnhanceUnit.seconds,
    EnhanceRange.limiterLookahead,
  ),

  /// Most gain added back after the limiter.
  limiterMakeupMax(
    EnhanceSettingName.limiterMakeupMax,
    EnhanceStage.loudness,
    EnhanceUnit.decibels,
    EnhanceRange.limiterMakeupMax,
  ),

  /// Silence kept before and after the singing when trimming.
  trimPadding(EnhanceSettingName.trimPadding, EnhanceStage.trim, EnhanceUnit.seconds, EnhanceRange.trimPadding),

  /// A block is sound when it is this many dB above the noise floor.
  trimAboveNoise(
    EnhanceSettingName.trimAboveNoise,
    EnhanceStage.trim,
    EnhanceUnit.decibels,
    EnhanceRange.trimAboveNoise,
  ),

  /// …and no more than this many dB under the loudest blocks.
  trimBelowLoud(EnhanceSettingName.trimBelowLoud, EnhanceStage.trim, EnhanceUnit.decibels, EnhanceRange.trimBelowLoud),

  /// Silence is always at least this many dB under the loudest blocks.
  trimSilenceBelowLoud(
    EnhanceSettingName.trimSilenceBelowLoud,
    EnhanceStage.trim,
    EnhanceUnit.decibels,
    EnhanceRange.trimSilenceBelowLoud,
  ),

  /// Fade where the take is cut.
  trimFade(EnhanceSettingName.trimFade, EnhanceStage.trim, EnhanceUnit.seconds, EnhanceRange.trimFade);

  /// The engine name of the setting.
  final String settingName;

  /// The step of the chain it belongs to.
  final EnhanceStage stage;

  /// The unit of its value.
  final EnhanceUnit unit;

  /// The values it can take.
  final EnhanceRange range;

  /// Whether it is one of the simple controls every user sees.
  final bool isSimple;

  /// Declares a control of [settingName] in [stage], its [unit] and [range].
  const EnhanceControl(this.settingName, this.stage, this.unit, this.range, {this.isSimple = false});

  /// The smallest value.
  double get min => range.min;

  /// The largest value.
  double get max => range.max;

  /// The step a slider moves in.
  double get step => range.step;

  /// The simple controls, in the order they are shown.
  static List<EnhanceControl> get simple => <EnhanceControl>[
    for (final EnhanceControl control in values)
      if (control.isSimple) control,
  ];

  /// The advanced controls of [stage].
  static List<EnhanceControl> advancedOf(EnhanceStage stage) => <EnhanceControl>[
    for (final EnhanceControl control in values)
      if (!control.isSimple && control.stage == stage) control,
  ];

  /// [value] inside the range of this control, on its step.
  double clamp(double value) {
    final double stepped = (value / step).round() * step;
    return stepped.clamp(min, max).toDouble();
  }
}

/// The values a control can take: from [min] to [max] in steps of [step].
final class EnhanceRange {
  /// How much the noise between the notes is lowered.
  static const EnhanceRange noiseReduction = EnhanceRange(0, 30, 1);

  /// Presence boost that makes the words clearer.
  static const EnhanceRange clarity = EnhanceRange(-6, 9, 0.5);

  /// High shelf that adds air and sparkle.
  static const EnhanceRange brightness = EnhanceRange(-6, 9, 0.5);

  /// Low-mid band: negative removes boominess, positive adds body.
  static const EnhanceRange boom = EnhanceRange(-12, 6, 0.5);

  /// Softening of the "s" and "sh" sounds.
  static const EnhanceRange sibilance = EnhanceRange(0, 15, 0.5);

  /// Compression ratio: higher evens the voice out more.
  static const EnhanceRange evenness = EnhanceRange(1, 8, 0.1);

  /// Loudness of the result.
  static const EnhanceRange loudness = EnhanceRange(-24, -9, 0.5);

  /// Corner of the rumble filter (0 = off).
  static const EnhanceRange highPass = EnhanceRange(0, 200, 5);

  /// Spreads above the noise median that still count as noise.
  static const EnhanceRange noiseSensitivity = EnhanceRange(0.5, 4, 0.1);

  /// Width of the soft band around the noise threshold.
  static const EnhanceRange noiseTransition = EnhanceRange(0, 20, 0.5);

  /// Most the tone balance may boost a band.
  static const EnhanceRange toneMaxBoost = EnhanceRange(0, 18, 0.5);

  /// Most the tone balance may cut a band.
  static const EnhanceRange toneMaxCut = EnhanceRange(0, 18, 0.5);

  /// Under this frequency the tone balance only cuts.
  static const EnhanceRange toneNoBoostBelow = EnhanceRange(50, 500, 10);

  /// Centre of the boom band.
  static const EnhanceRange boomFrequency = EnhanceRange(100, 600, 10);

  /// Centre of the presence band.
  static const EnhanceRange clarityFrequency = EnhanceRange(1500, 6000, 100);

  /// Corner of the air shelf.
  static const EnhanceRange brightnessFrequency = EnhanceRange(6000, 16000, 250);

  /// Bottom of the band the de-esser lowers.
  static const EnhanceRange deEssLow = EnhanceRange(3000, 8000, 100);

  /// Top of the band the de-esser lowers.
  static const EnhanceRange deEssHigh = EnhanceRange(6000, 12000, 100);

  /// The de-esser acts when its band is less than this many dB under the voice.
  static const EnhanceRange deEssAboveVoice = EnhanceRange(0, 20, 0.5);

  /// Attack time of the de-esser.
  static const EnhanceRange deEssAttack = EnhanceRange(0.0005, 0.02, 0.0005);

  /// Release time of the de-esser.
  static const EnhanceRange deEssRelease = EnhanceRange(0.01, 0.3, 0.01);

  /// Threshold of the compressor, relative to the loudness; above 0 only the peaks.
  static const EnhanceRange compressionThreshold = EnhanceRange(-30, 10, 0.5);

  /// Attack time of the compressor.
  static const EnhanceRange compressionAttack = EnhanceRange(0.001, 0.1, 0.001);

  /// Release time of the compressor.
  static const EnhanceRange compressionRelease = EnhanceRange(0.02, 1, 0.01);

  /// Width of the soft knee of the compressor.
  static const EnhanceRange compressionKnee = EnhanceRange(0, 12, 0.5);

  /// Ratio of the expander that keeps the pauses quiet (1 = off).
  static const EnhanceRange expanderRatio = EnhanceRange(1, 4, 0.1);

  /// The expander works on what is this many dB under the loudness.
  static const EnhanceRange expanderBelow = EnhanceRange(5, 40, 1);

  /// Most the expander lowers anything.
  static const EnhanceRange expanderFloor = EnhanceRange(-30, 0, 1);

  /// Time the expander takes to open when the voice comes back.
  static const EnhanceRange expanderOpen = EnhanceRange(0.001, 0.05, 0.001);

  /// Time the expander takes to close after a phrase.
  static const EnhanceRange expanderClose = EnhanceRange(0.02, 1, 0.01);

  /// Level of the sides under the voice when widening a mono take.
  static const EnhanceRange monoWidth = EnhanceRange(-30, -3, 0.5);

  /// Bottom of the band of the reflections.
  static const EnhanceRange monoWidthLow = EnhanceRange(100, 1000, 10);

  /// Top of the band of the reflections.
  static const EnhanceRange monoWidthHigh = EnhanceRange(3000, 12000, 100);

  /// Most the loudness step raises a quiet take.
  static const EnhanceRange maxGain = EnhanceRange(0, 60, 1);

  /// Ceiling of the limiter.
  static const EnhanceRange truePeak = EnhanceRange(-6, 0, 0.1);

  /// Release time of the limiter.
  static const EnhanceRange limiterRelease = EnhanceRange(0.01, 0.5, 0.01);

  /// How far ahead the limiter looks for a peak.
  static const EnhanceRange limiterLookahead = EnhanceRange(0.001, 0.02, 0.001);

  /// Most gain added back after the limiter.
  static const EnhanceRange limiterMakeupMax = EnhanceRange(0, 12, 0.5);

  /// Silence kept before and after the singing when trimming.
  static const EnhanceRange trimPadding = EnhanceRange(0, 2, 0.05);

  /// A block is sound when it is this many dB above the noise floor.
  static const EnhanceRange trimAboveNoise = EnhanceRange(0, 30, 1);

  /// …and no more than this many dB under the loudest blocks.
  static const EnhanceRange trimBelowLoud = EnhanceRange(10, 80, 1);

  /// Silence is always at least this many dB under the loudest blocks.
  static const EnhanceRange trimSilenceBelowLoud = EnhanceRange(5, 60, 1);

  /// Fade where the take is cut.
  static const EnhanceRange trimFade = EnhanceRange(0, 0.2, 0.005);

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The step a slider moves in.
  final double step;

  /// Creates an [EnhanceRange].
  const EnhanceRange(this.min, this.max, this.step);
}

/// The engine names of the settings the user can change.
abstract final class EnhanceSettingName {
  /// How much the noise between the notes is lowered.
  static const String noiseReduction = 'noise_reduction_db';

  /// Presence boost that makes the words clearer.
  static const String clarity = 'presence_db';

  /// High shelf that adds air and sparkle.
  static const String brightness = 'air_db';

  /// Low-mid band: negative removes boominess, positive adds body.
  static const String boom = 'mud_cut_db';

  /// Softening of the "s" and "sh" sounds.
  static const String sibilance = 'de_ess_db';

  /// Compression ratio: higher evens the voice out more.
  static const String evenness = 'compression_ratio';

  /// Loudness of the result.
  static const String loudness = 'target_lufs';

  /// Corner of the rumble filter (0 = off).
  static const String highPass = 'high_pass_hz';

  /// Spreads above the noise median that still count as noise.
  static const String noiseSensitivity = 'noise_sensitivity';

  /// Width of the soft band around the noise threshold.
  static const String noiseTransition = 'noise_transition_db';

  /// Most the tone balance may boost a band.
  static const String toneMaxBoost = 'tone_max_boost_db';

  /// Most the tone balance may cut a band.
  static const String toneMaxCut = 'tone_max_cut_db';

  /// Under this frequency the tone balance only cuts.
  static const String toneNoBoostBelow = 'tone_no_boost_below_hz';

  /// Centre of the boom band.
  static const String boomFrequency = 'mud_hz';

  /// Centre of the presence band.
  static const String clarityFrequency = 'presence_hz';

  /// Corner of the air shelf.
  static const String brightnessFrequency = 'air_hz';

  /// Bottom of the band the de-esser lowers.
  static const String deEssLow = 'de_ess_low_hz';

  /// Top of the band the de-esser lowers.
  static const String deEssHigh = 'de_ess_high_hz';

  /// The de-esser acts when its band is less than this many dB under the voice.
  static const String deEssAboveVoice = 'de_ess_above_voice_db';

  /// Attack time of the de-esser.
  static const String deEssAttack = 'de_ess_attack_s';

  /// Release time of the de-esser.
  static const String deEssRelease = 'de_ess_release_s';

  /// Threshold of the compressor, relative to the loudness; above 0 only the peaks.
  static const String compressionThreshold = 'compression_threshold_db';

  /// Attack time of the compressor.
  static const String compressionAttack = 'compression_attack_s';

  /// Release time of the compressor.
  static const String compressionRelease = 'compression_release_s';

  /// Width of the soft knee of the compressor.
  static const String compressionKnee = 'compression_knee_db';

  /// Ratio of the expander that keeps the pauses quiet (1 = off).
  static const String expanderRatio = 'expander_ratio';

  /// The expander works on what is this many dB under the loudness.
  static const String expanderBelow = 'expander_below_db';

  /// Most the expander lowers anything.
  static const String expanderFloor = 'expander_floor_db';

  /// Time the expander takes to open when the voice comes back.
  static const String expanderOpen = 'expander_open_s';

  /// Time the expander takes to close after a phrase.
  static const String expanderClose = 'expander_close_s';

  /// Level of the sides under the voice when widening a mono take.
  static const String monoWidth = 'mono_width_db';

  /// Bottom of the band of the reflections.
  static const String monoWidthLow = 'mono_width_low_hz';

  /// Top of the band of the reflections.
  static const String monoWidthHigh = 'mono_width_high_hz';

  /// Most the loudness step raises a quiet take.
  static const String maxGain = 'max_gain_db';

  /// Ceiling of the limiter.
  static const String truePeak = 'true_peak_db';

  /// Release time of the limiter.
  static const String limiterRelease = 'limiter_release_s';

  /// How far ahead the limiter looks for a peak.
  static const String limiterLookahead = 'limiter_lookahead_s';

  /// Most gain added back after the limiter.
  static const String limiterMakeupMax = 'limiter_makeup_max_db';

  /// Silence kept before and after the singing when trimming.
  static const String trimPadding = 'trim_padding_s';

  /// A block is sound when it is this many dB above the noise floor.
  static const String trimAboveNoise = 'trim_above_noise_db';

  /// …and no more than this many dB under the loudest blocks.
  static const String trimBelowLoud = 'trim_below_loud_db';

  /// Silence is always at least this many dB under the loudest blocks.
  static const String trimSilenceBelowLoud = 'trim_silence_below_loud_db';

  /// Fade where the take is cut.
  static const String trimFade = 'trim_fade_s';
}
