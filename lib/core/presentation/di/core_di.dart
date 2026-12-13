import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

import '../../data/data_sources/app_files_data_source.dart';
import '../../data/data_sources/audio_worker_data_source.dart';
import '../../data/data_sources/browser_files_data_source.dart';
import '../../data/data_sources/disk_files_data_source.dart';
import '../../data/data_sources/local_storage_service.dart';
import '../../data/data_sources/system_files_data_source.dart';
import '../../data/models/audio_work.dart';
import '../../domain/entities/disposable_resource.dart';

/// GetIt `dispose:` callback: calls our [DisposableResource.dispose] if [instance] owns resources.
FutureOr<void> disposeResource(Object instance) => instance is DisposableResource ? instance.dispose() : null;

/// Registers app-wide services used by every feature.
///
/// [LocalStorageService] prepares Hive; features that keep data on the device
/// depend on it. [SystemFilesDataSource] shares files and opens folders.
/// [AppFilesDataSource] keeps the takes. [audioWork] is what the audio worker of the web version runs.
void registerAndInitCore({required AudioWork audioWork}) {
  di.registerSingleton<Logger>(Logger());
  di.registerSingletonAsync<LocalStorageService>(() => LocalStorageService().init());
  di.registerSingletonAsync<AppFilesDataSource>(
    () async =>
        kIsWeb ? await BrowserFilesDataSource(storage: di<LocalStorageService>()).init() : const DiskFilesDataSource(),
    dependsOn: <Type>[LocalStorageService],
  );
  di.registerLazySingleton<SystemFilesDataSource>(() => SystemFilesDataSource(files: di<AppFilesDataSource>()));
  di.registerLazySingleton<AudioWorkerDataSource>(
    () => AudioWorkerDataSource(workInPage: audioWork),
    dispose: disposeResource,
  );
}
