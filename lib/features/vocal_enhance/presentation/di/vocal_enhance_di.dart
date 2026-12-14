import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/data_sources/local_storage_service.dart';
import '../../../../core/presentation/di/core_di.dart';
import '../../data/data_sources/browser_vocal_enhance_data_source.dart';
import '../../data/data_sources/package_vocal_enhance_data_source.dart';
import '../../data/data_sources/hive_enhance_options_service.dart';
import '../../data/data_sources/vocal_enhance_data_source.dart';
import '../../data/repositories/vocal_enhance_repository_impl.dart';
import '../../domain/repositories/vocal_enhance_repository.dart';
import '../../domain/use_cases/analyze_recording_use_case.dart';
import '../../domain/use_cases/enhance_recording_use_case.dart';
import '../../domain/use_cases/reset_enhance_options_use_case.dart';
import '../../domain/use_cases/save_enhance_options_use_case.dart';
import '../../domain/use_cases/watch_enhance_options_use_case.dart';
import '../../domain/use_cases/watch_enhance_progress_use_case.dart';

/// Registers the vocal_enhance feature.
///
/// The options wait for their Hive box; every request runs the pure-Dart engine in a background
/// isolate.
void registerAndInitVocalEnhance() {
  // 1. data sources
  di.registerLazySingleton<VocalEnhanceDataSource>(
    () => kIsWeb
        ? BrowserVocalEnhanceDataSource(files: di<AppFilesDataSource>(), worker: di<AudioWorkerDataSource>())
        : PackageVocalEnhanceDataSource(),
    dispose: disposeResource,
  );
  di.registerSingletonAsync<HiveEnhanceOptionsService>(
    () => HiveEnhanceOptionsService(storage: di<LocalStorageService>()).init(),
    dependsOn: <Type>[LocalStorageService],
  );

  // 2. repositories
  di.registerSingletonWithDependencies<VocalEnhanceRepository>(
    () => VocalEnhanceRepositoryImpl(
      dataSource: di<VocalEnhanceDataSource>(),
      store: di<HiveEnhanceOptionsService>(),
      logger: di<Logger>(),
    ).init(),
    dependsOn: <Type>[HiveEnhanceOptionsService, AppFilesDataSource],
    dispose: disposeResource,
  );

  // 3. use cases
  di.registerLazySingleton<EnhanceRecordingUseCase>(() => EnhanceRecordingUseCase(di<VocalEnhanceRepository>()));
  di.registerLazySingleton<AnalyzeRecordingUseCase>(() => AnalyzeRecordingUseCase(di<VocalEnhanceRepository>()));
  di.registerLazySingleton<WatchEnhanceOptionsUseCase>(() => WatchEnhanceOptionsUseCase(di<VocalEnhanceRepository>()));
  di.registerLazySingleton<SaveEnhanceOptionsUseCase>(() => SaveEnhanceOptionsUseCase(di<VocalEnhanceRepository>()));
  di.registerLazySingleton<ResetEnhanceOptionsUseCase>(() => ResetEnhanceOptionsUseCase(di<VocalEnhanceRepository>()));
  di.registerLazySingleton<WatchEnhanceProgressUseCase>(
    () => WatchEnhanceProgressUseCase(di<VocalEnhanceRepository>()),
  );
}
