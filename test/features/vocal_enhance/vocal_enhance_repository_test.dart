import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/local_storage_service.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/data_sources/hive_enhance_options_service.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/data_sources/package_vocal_enhance_data_source.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/data_sources/vocal_enhance_data_source.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/enhance_progress_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/enhance_report_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/models/recording_analysis_model.dart';
import 'package:hitwave.cover/features/vocal_enhance/data/repositories/vocal_enhance_repository_impl.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_control.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_options.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_preset.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_progress.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_report.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/enhance_recording_use_case.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/reset_enhance_options_use_case.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/use_cases/save_enhance_options_use_case.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:logger/logger.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/vocal_enhance_failure.dart';
import 'package:hitwave.cover/features/vocal_enhance/domain/entities/enhance_setting.dart';

const RecordingAnalysisModel analysis = RecordingAnalysisModel(
  durationSeconds: 3,
  sampleRate: 48000,
  channels: 1,
  integratedLufs: -14,
  truePeakDb: -1,
  clippedPercent: 0,
  noiseFloorDb: -60,
  signalToNoiseDb: 40,
  isClipped: false,
  isTooQuiet: false,
  isNoisy: false,
);

/// An engine that reports two steps and succeeds, or fails with [error].
final class FakeEngine implements VocalEnhanceDataSource {
  final String? error;
  final List<String> presets = <String>[];
  final List<Map<String, double>> settings = <Map<String, double>>[];
  final List<EnhanceProgress?> progressSeen = <EnhanceProgress?>[];
  VocalEnhanceRepositoryImpl? repository;

  FakeEngine({this.error});

  @override
  Map<String, double> presetValues(String preset) => <String, double>{
    'air_db': 0,
    'noise_reduction_db': preset == 'studio' ? 22 : 16,
  };

  @override
  Future<RecordingAnalysisModel> analyze(String inputPath) async {
    final String? failure = error;
    if (failure != null) {
      throw VocalEnhanceEngineException(failure);
    }
    return analysis;
  }

  @override
  Future<EnhanceReportModel> enhance({
    required String inputPath,
    required String outputPath,
    required String preset,
    required Map<String, double> settings,
    required void Function(EnhanceProgressModel progress) onProgress,
  }) async {
    presets.add(preset);
    this.settings.add(settings);
    for (int step = 1; step <= 2; step++) {
      onProgress(EnhanceProgressModel(step: step, steps: 2, label: 'step', fraction: (step - 1) / 2));
      progressSeen.add(repository?.watchProgress().value);
    }
    final String? failure = error;
    if (failure != null) {
      throw VocalEnhanceEngineException(failure);
    }
    return EnhanceReportModel(
      inputPath: inputPath,
      outputPath: outputPath,
      settings: settings,
      before: analysis,
      after: analysis,
      secondsSpent: 0.5,
    );
  }
}

void main() {
  late FakeEngine engine;
  late VocalEnhanceRepositoryImpl repository;
  late EnhanceRecordingUseCase enhanceRecordingUseCase;

  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('hitwave_vocal_enhance_test');
    Hive.init(directory.path);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  Future<void> build({String? error}) async {
    engine = FakeEngine(error: error);
    repository = VocalEnhanceRepositoryImpl(
      dataSource: engine,
      store: await HiveEnhanceOptionsService(storage: LocalStorageService()).init(),
      logger: Logger(level: Level.off),
    ).init();
    engine.repository = repository;
    enhanceRecordingUseCase = EnhanceRecordingUseCase(repository);
  }

  test('enhances with the preset name and the room tone, and shows the progress meanwhile', () async {
    await build();

    final Result<EnhanceReport, VocalEnhanceFailure> result = await enhanceRecordingUseCase(
      inputPath: '/raw.wav',
      outputPath: '/clean.wav',
      preset: EnhancePreset.studio,
      roomToneSeconds: 1.5,
      trimSilence: true,
      settings: const <EnhanceSetting>[EnhanceSetting('air_db', 3)],
    );

    expect(result.isSuccess, isTrue);
    expect(engine.presets, <String>['studio']);
    expect(engine.settings.single, <String, double>{'air_db': 3, 'noise_profile_seconds': 1.5, 'trim_silence': 1});
    expect(engine.progressSeen.map((EnhanceProgress? p) => p?.step), <int>[1, 2]);
    expect(repository.watchProgress().value, isNull);
  });

  test('leaves the noise profile to the engine without a room tone', () async {
    await build();

    await enhanceRecordingUseCase(inputPath: '/raw.wav', outputPath: '/clean.wav');

    expect(engine.presets, <String>['natural']);
    expect(engine.settings.single, isEmpty);
  });

  test('an engine error becomes a failure and the progress is cleared', () async {
    await build(error: 'no such file: /raw.wav');

    final Result<EnhanceReport, VocalEnhanceFailure> result = await enhanceRecordingUseCase(
      inputPath: '/raw.wav',
      outputPath: '/clean.wav',
    );

    expect(
      result,
      isA<FailureResult<EnhanceReport, VocalEnhanceFailure>>().having(
        (FailureResult<EnhanceReport, VocalEnhanceFailure> f) => f.failure,
        'failure',
        VocalEnhanceFailure.enhance,
      ),
    );
    expect(repository.watchProgress().value, isNull);
    expect((await repository.analyzeRecording('/raw.wav')).isFailure, isTrue);
  });

  test('the use case rejects bad paths and a negative room tone without the engine', () async {
    await build();

    for (final Future<Result<EnhanceReport, VocalEnhanceFailure>> request
        in <Future<Result<EnhanceReport, VocalEnhanceFailure>>>[
          enhanceRecordingUseCase(inputPath: '/a.wav', outputPath: '/a.wav'),
          enhanceRecordingUseCase(inputPath: '/a.wav', outputPath: '/a.mp3'),
          enhanceRecordingUseCase(inputPath: '/a.wav', outputPath: '/b.wav', roomToneSeconds: -1),
        ]) {
      expect((await request).isFailure, isTrue);
    }
    expect(engine.presets, isEmpty);
  });

  test('the options start natural with the preset values and survive a restart', () async {
    await build();
    final EnhanceOptions start = repository.watchOptions().value;
    expect(start.preset, EnhancePreset.natural);
    expect(start.changes, isEmpty);
    expect(start.valueOf('noise_reduction_db'), 16);

    final EnhanceOptions studio = start.copyWith(preset: EnhancePreset.studio).withValue('air_db', 3);
    expect((await SaveEnhanceOptionsUseCase(repository)(studio)).isSuccess, isTrue);

    await Hive.close();
    Hive.init(directory.path);
    await build();
    final EnhanceOptions saved = repository.watchOptions().value;
    expect(saved.preset, EnhancePreset.studio);
    expect(saved.valueOf('noise_reduction_db'), 22);
    expect(saved.valueOf('air_db'), 3);
    expect(saved.isChanged('air_db'), isTrue);
    expect(saved.isChanged('noise_reduction_db'), isFalse);

    await ResetEnhanceOptionsUseCase(repository)();
    expect(repository.watchOptions().value.isDefault, isTrue);
    expect(repository.watchOptions().value.valueOf('noise_reduction_db'), 16);
  });

  test('a value equal to the preset is no change, and a saved change is kept in its range', () async {
    await build();
    final EnhanceOptions start = repository.watchOptions().value;
    expect(start.withValue('air_db', 0).changes, isEmpty);

    await SaveEnhanceOptionsUseCase(repository)(start.withValue('air_db', 40).withValue('presence_db', 1.26));
    final EnhanceOptions saved = repository.watchOptions().value;
    expect(saved.valueOf('air_db'), EnhanceControl.brightness.max);
    expect(saved.valueOf('presence_db'), 1.5);
  });

  test('every control is a setting of the engine and its range holds every preset value', () {
    final PackageVocalEnhanceDataSource engine = PackageVocalEnhanceDataSource();
    for (final EnhancePreset preset in EnhancePreset.values) {
      final Map<String, double> values = engine.presetValues(preset.name);
      for (final EnhanceControl control in EnhanceControl.values) {
        final double? value = values[control.settingName];
        expect(value, isNotNull, reason: '${control.settingName} is not an engine setting');
        expect(
          value! >= control.min && value <= control.max,
          isTrue,
          reason: '${preset.name}: ${control.name} = $value',
        );
      }
    }
    expect(EnhanceControl.simple.length, 7);
  });
}
