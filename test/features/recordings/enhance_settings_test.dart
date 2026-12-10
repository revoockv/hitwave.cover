import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/core/presentation/l10n/app_translations.dart';
import 'package:hitwave.cover/features/recordings/data/data_sources/enhance_sample_service.dart';
import 'package:hitwave.cover/features/recordings/data/repositories/enhance_sample_repository_impl.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/enhance_sample.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/playback_state.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording_version.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recordings_failure.dart';
import 'package:hitwave.cover/features/recordings/domain/repositories/enhance_sample_repository.dart';
import 'package:hitwave.cover/features/recordings/domain/repositories/playback_repository.dart';
import 'package:hitwave.cover/features/recordings/domain/use_cases/play_enhance_sample_use_case.dart';
import 'package:hitwave.cover/features/recordings/domain/use_cases/prepare_enhance_sample_use_case.dart';
import 'package:hitwave.cover/features/recordings/domain/use_cases/stop_playback_use_case.dart';
import 'package:hitwave.cover/features/recordings/domain/use_cases/watch_enhance_sample_preparing_use_case.dart';
import 'package:hitwave.cover/features/recordings/domain/use_cases/watch_playback_use_case.dart';
import 'package:hitwave.cover/features/recordings/presentation/pages/enhance_settings_page.dart';
import 'package:hitwave.cover/features/recordings/presentation/widgets/enhance_control_slider_widget.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_control.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_options.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_preset.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_progress.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_report.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_setting.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/recording_analysis.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/vocal_enhance_failure.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/repositories/vocal_enhance_repository.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/reset_enhance_options_use_case.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/save_enhance_options_use_case.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/watch_enhance_options_use_case.dart';
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

const RecordingAnalysis analysis = RecordingAnalysis(
  durationSeconds: 6,
  sampleRate: 48000,
  channels: 1,
  integratedLufs: -15,
  truePeakDb: -1,
  clippedPercent: 0,
  noiseFloorDb: -60,
  signalToNoiseDb: 40,
  isClipped: false,
  isTooQuiet: false,
  isNoisy: false,
);

/// An engine that copies the clip and keeps the options in memory.
final class FakeEngine implements VocalEnhanceRepository {
  final ValueNotifier<EnhanceOptions> options = ValueNotifier<EnhanceOptions>(
    EnhanceOptions.initial.copyWith(
      presetValues: <EnhanceSetting>[
        for (final EnhanceControl control in EnhanceControl.values)
          EnhanceSetting(control.settingName, control.clamp((control.min + control.max) / 2)),
      ],
    ),
  );
  int enhanced = 0;

  @override
  ValueListenable<EnhanceOptions> watchOptions() => options;

  @override
  Future<Result<void, VocalEnhanceFailure>> saveOptions(EnhanceOptions value) async {
    options.value = value.copyWith(presetValues: options.value.presetValues);
    return Result.ok;
  }

  @override
  ValueListenable<EnhanceProgress?> watchProgress() => ValueNotifier<EnhanceProgress?>(null);

  @override
  Future<Result<RecordingAnalysis, VocalEnhanceFailure>> analyzeRecording(String path) async =>
      const Result.success(analysis);

  @override
  Future<Result<EnhanceReport, VocalEnhanceFailure>> enhanceRecording({
    required String inputPath,
    required String outputPath,
    required EnhancePreset preset,
    required double? roomToneSeconds,
    required bool trimSilence,
    required List<EnhanceSetting> settings,
  }) async {
    enhanced++;
    await File(inputPath).copy(outputPath);
    return Result.success(
      EnhanceReport(
        inputPath: inputPath,
        outputPath: outputPath,
        settings: settings,
        before: analysis,
        after: analysis,
        secondsSpent: 0.1,
      ),
    );
  }
}

/// A player that only remembers what it was asked to play.
final class FakePlayback implements PlaybackRepository {
  final ValueNotifier<PlaybackState> state = ValueNotifier<PlaybackState>(PlaybackState.stopped);
  final List<(String?, RecordingVersion)> played = <(String?, RecordingVersion)>[];

  @override
  ValueListenable<PlaybackState> watchPlayback() => state;

  @override
  Future<Result<void, RecordingsFailure>> play({required Recording recording, required RecordingVersion version}) =>
      throw UnimplementedError();

  @override
  Future<Result<void, RecordingsFailure>> playSample({
    required EnhanceSample sample,
    required RecordingVersion version,
  }) async {
    played.add((version == RecordingVersion.enhanced ? sample.enhancedPath : sample.rawPath, version));
    state.value = PlaybackState(
      recordingId: EnhanceSample.id,
      version: version,
      isPlaying: true,
      position: Duration.zero,
      duration: const Duration(seconds: 6),
    );
    return Result.ok;
  }

  @override
  Future<Result<void, RecordingsFailure>> togglePause() async => Result.ok;

  @override
  Future<Result<void, RecordingsFailure>> stop() async {
    state.value = PlaybackState.stopped;
    return Result.ok;
  }
}

void main() {
  late Directory directory;
  late FakeEngine engine;
  late FakePlayback playback;
  late EnhanceSampleRepositoryImpl samples;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('hitwave_enhance_sample_test');
    engine = FakeEngine();
    playback = FakePlayback();
    samples = EnhanceSampleRepositoryImpl(
      files: EnhanceSampleService(cacheFolder: () async => directory, readAsset: () async => <int>[1, 2, 3]),
      engine: engine,
      logger: Logger(level: Level.off),
    );
  });

  tearDown(() async {
    await di.reset();
    await directory.delete(recursive: true);
  });

  test('the clip is enhanced again only when the options changed', () async {
    final Result<EnhanceSample, RecordingsFailure> raw = await samples.prepare(enhanced: false);
    expect((raw as SuccessResult<EnhanceSample, RecordingsFailure>).value.enhancedPath, isNull);
    expect(File(raw.value.rawPath).readAsBytesSync(), <int>[1, 2, 3]);

    await samples.prepare(enhanced: true);
    await samples.prepare(enhanced: true);
    expect(engine.enhanced, 1);

    await engine.saveOptions(engine.options.value.withValue('air_db', 3));
    final Result<EnhanceSample, RecordingsFailure> again = await samples.prepare(enhanced: true);
    expect(engine.enhanced, 2);
    expect((again as SuccessResult<EnhanceSample, RecordingsFailure>).value.enhancedPath, isNotNull);
  });

  void register() {
    di
      ..registerSingleton<EnhanceSampleRepository>(samples)
      ..registerSingleton<WatchEnhanceOptionsUseCase>(WatchEnhanceOptionsUseCase(engine))
      ..registerSingleton<SaveEnhanceOptionsUseCase>(SaveEnhanceOptionsUseCase(engine))
      ..registerSingleton<ResetEnhanceOptionsUseCase>(ResetEnhanceOptionsUseCase(engine))
      ..registerSingleton<PrepareEnhanceSampleUseCase>(PrepareEnhanceSampleUseCase(samples))
      ..registerSingleton<WatchEnhanceSamplePreparingUseCase>(WatchEnhanceSamplePreparingUseCase(samples))
      ..registerSingleton<PlayEnhanceSampleUseCase>(PlayEnhanceSampleUseCase(playback))
      ..registerSingleton<StopPlaybackUseCase>(StopPlaybackUseCase(playback))
      ..registerSingleton<WatchPlaybackUseCase>(WatchPlaybackUseCase(playback));
  }

  Future<void> show(WidgetTester tester, String language) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: const <Locale>[Locale('en'), Locale('isv')],
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          TranslationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          FallbackCupertinoLocalizationsDelegate(),
        ],
        home: const EnhanceSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final String language in <String>['en', 'isv']) {
    testWidgets('fits a 320 px phone with the advanced values open in $language', (WidgetTester tester) async {
      register();
      await show(tester, language);
      final Finder list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.byType(ExpansionTile), 200, scrollable: list);
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(language == 'en' ? 'Fade at the cut' : 'Угасање при одрєзу'),
        300,
        scrollable: list,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a moved slider is saved, the preset starts again, the clip plays both versions', (
    WidgetTester tester,
  ) async {
    register();
    await show(tester, 'en');
    final Finder list = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(find.text('Noise reduction'), 200, scrollable: list);
    await tester.drag(
      find.descendant(
        of: find.widgetWithText(EnhanceControlSliderWidget, 'Noise reduction'),
        matching: find.byType(Slider),
      ),
      const Offset(60, 0),
    );
    await tester.pumpAndSettle();
    expect(engine.options.value.isChanged('noise_reduction_db'), isTrue);
    expect(find.textContaining('changed'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Studio'), -200, scrollable: list);
    await tester.ensureVisible(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    expect(engine.options.value.preset, EnhancePreset.studio);
    expect(engine.options.value.changes, isEmpty);

    await tester.scrollUntilVisible(find.text('Original'), -200, scrollable: list);
    await tester.ensureVisible(find.text('Original'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => tester.tap(find.text('Original')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(playback.played.single.$2, RecordingVersion.original);
    expect(find.textContaining('Stop'), findsOneWidget);

    await tester.tap(find.byTooltip('Reset to default'));
    await tester.pumpAndSettle();
    expect(engine.options.value.isDefault, isTrue);
    expect(find.text('Back to the default settings'), findsOneWidget);
  });
}
