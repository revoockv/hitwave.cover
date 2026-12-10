import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/domain/entities/result.dart';
import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../../vocal_enhance/domain/entities/enhance_control.dart';
import '../../../vocal_enhance/domain/entities/enhance_options.dart';
import '../../../vocal_enhance/domain/entities/enhance_preset.dart';
import '../../../vocal_enhance/domain/entities/enhance_setting.dart';
import '../../../vocal_enhance/domain/entities/vocal_enhance_failure.dart';
import '../../../vocal_enhance/presentation/di/vocal_enhance_getters.dart';
import '../../../vocal_enhance/presentation/l10n/vocal_enhance_texts.dart';
import '../../domain/entities/enhance_sample.dart';
import '../../domain/entities/recording_version.dart';
import '../../domain/entities/recordings_failure.dart';
import '../controllers/enhance_settings_controller.dart';
import '../di/recordings_getters.dart';
import '../l10n/recordings_texts.dart';
import '../widgets/enhance_sample_player_widget.dart';
import '../wrappers/enhance_control_wrapper.dart';
import '../wrappers/enhance_preset_wrapper.dart';
import '../wrappers/enhance_sample_player_wrapper.dart';

/// How takes are enhanced: a test clip to listen to, the preset, the simple sliders and every
/// other value of the chain under "Advanced".
///
/// A slider shows its value while it moves and stores it when the finger is lifted; new takes and
/// "Enhance again" use the stored values.
final class EnhanceSettingsPage extends WatchingWidget {
  /// Creates the page.
  const EnhanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final EnhanceSettingsController enhanceSettingsController = createOnce(
      _createController,
      dispose: _disposeController,
    );
    final Translations t = context.t;
    final ThemeData theme = Theme.of(context);
    final TextStyle? sectionStyle = theme.textTheme.titleSmall;

    Widget controlOf(EnhanceControl control) => EnhanceControlWrapper(
      key: ValueKey<EnhanceControl>(control),
      control: control,
      draftSetting: enhanceSettingsController.draftSettingController,
      labelText: control.label(t),
      hintText: control.hint(t),
      changedLabel: t.enhance.changed,
      onChanged: (EnhanceControl control, double value) => _onChanged(enhanceSettingsController, control, value),
      onChangeEnd: (EnhanceControl control, double value) =>
          _onChangeEnd(context, enhanceSettingsController, control, value),
    );

    return PopScope(
      onPopInvokedWithResult: _onPopped,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.enhance.title),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.restart_alt),
              tooltip: t.enhance.reset,
              onPressed: () => _onResetPressed(context),
            ),
          ],
        ),
        body: ListView(
          padding: AppTheme.clearOfSystemBar(context, const EdgeInsets.only(bottom: AppTheme.spacingLarge)),
          children: <Widget>[
            EnhanceSamplePlayerWrapper(
              texts: EnhanceSamplePlayerTexts(
                titleText: t.enhance.sample.title,
                hintText: t.enhance.sample.hint,
                originalLabel: t.enhance.sample.original,
                enhancedLabel: t.enhance.sample.enhanced,
                stopLabel: t.enhance.sample.stop,
                preparingText: t.enhance.sample.preparing,
              ),
              onPlayPressed: (RecordingVersion version) => _onPlayPressed(context, version),
              onStopPressed: _onStopPressed,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMedium),
              child: Text(t.enhance.appliesHint, style: theme.textTheme.bodySmall),
            ),
            ListTile(
              title: Text(t.enhance.preset, style: sectionStyle),
              subtitle: Text(t.enhance.presetHint),
            ),
            EnhancePresetWrapper(
              labelOf: (EnhancePreset preset) => preset.label(t),
              hintOf: (EnhancePreset preset) => preset.hint(t),
              onSelected: (EnhancePreset preset) => _onPresetSelected(context, preset),
            ),
            ListTile(title: Text(t.enhance.main, style: sectionStyle)),
            for (final EnhanceControl control in EnhanceControl.simple) controlOf(control),
            ExpansionTile(
              title: Text(t.enhance.advanced, style: sectionStyle),
              subtitle: Text(t.enhance.advancedHint),
              children: <Widget>[
                for (final EnhanceStage stage in EnhanceStage.values)
                  if (EnhanceControl.advancedOf(stage).isNotEmpty) ...<Widget>[
                    ListTile(title: Text(stage.title(t), style: theme.textTheme.labelLarge)),
                    for (final EnhanceControl control in EnhanceControl.advancedOf(stage)) controlOf(control),
                  ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  static EnhanceSettingsController _createController() => EnhanceSettingsController();

  static void _disposeController(EnhanceSettingsController enhanceSettingsController) =>
      enhanceSettingsController.dispose();

  /// Stops the test clip when the page closes.
  static void _onPopped(bool didPop, Object? result) {
    if (didPop) _onStopPressed();
  }

  static void _onChanged(EnhanceSettingsController enhanceSettingsController, EnhanceControl control, double value) {
    enhanceSettingsController.draftSettingController.value = EnhanceSetting(control.settingName, control.clamp(value));
  }

  static Future<void> _onChangeEnd(
    BuildContext context,
    EnhanceSettingsController enhanceSettingsController,
    EnhanceControl control,
    double value,
  ) async {
    final EnhanceOptions options = watchEnhanceOptionsUseCase().value;
    final Future<Result<void, VocalEnhanceFailure>> saving = saveEnhanceOptionsUseCase(
      options.withValue(control.settingName, control.clamp(value)),
    );
    // The stored value is shown at once, so the slider does not jump back while it is written.
    if (!enhanceSettingsController.isDisposed) enhanceSettingsController.draftSettingController.value = null;
    await _showFailure(context, saving);
  }

  static Future<void> _onPresetSelected(BuildContext context, EnhancePreset preset) {
    final EnhanceOptions options = watchEnhanceOptionsUseCase().value;
    if (options.preset == preset) return Future<void>.value();
    return _showFailure(
      context,
      saveEnhanceOptionsUseCase(options.copyWith(preset: preset, changes: const <EnhanceSetting>[])),
    );
  }

  static Future<void> _onResetPressed(BuildContext context) async {
    final Translations t = context.t;
    final Result<void, VocalEnhanceFailure> result = await resetEnhanceOptionsUseCase();
    if (!context.mounted) return;
    _showMessage(
      context,
      result.when(success: (void _) => t.enhance.resetDone, failure: (VocalEnhanceFailure failure) => failure.text(t)),
    );
  }

  static Future<void> _onPlayPressed(BuildContext context, RecordingVersion version) async {
    final Result<EnhanceSample, RecordingsFailure> prepared = await prepareEnhanceSampleUseCase(
      enhanced: version == RecordingVersion.enhanced,
    );
    final Result<void, RecordingsFailure> played = switch (prepared) {
      SuccessResult<EnhanceSample, RecordingsFailure>(:final EnhanceSample value) => await playEnhanceSampleUseCase(
        sample: value,
        version: version,
      ),
      FailureResult<EnhanceSample, RecordingsFailure>(:final RecordingsFailure failure) => Result.failure(failure),
    };
    if (played case FailureResult<void, RecordingsFailure>(:final RecordingsFailure failure)) {
      if (context.mounted) _showMessage(context, failure.text(context.t));
    }
  }

  static void _onStopPressed() {
    stopPlaybackUseCase();
  }

  static Future<void> _showFailure(BuildContext context, Future<Result<void, VocalEnhanceFailure>> action) async {
    final Result<void, VocalEnhanceFailure> result = await action;
    if (result case FailureResult<void, VocalEnhanceFailure>(:final VocalEnhanceFailure failure)) {
      if (context.mounted) _showMessage(context, failure.text(context.t));
    }
  }

  static void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}
