import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/browser_files_data_source.dart';
import '../../../../core/data/data_sources/local_storage_service.dart';
import '../../../../core/presentation/di/core_di.dart';
import '../../data/data_sources/external_links_data_source.dart';
import '../../data/data_sources/hive_settings_service.dart';
import '../../data/data_sources/storage_estimate_data_source.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/storage_repository_impl.dart';
import '../../data/repositories/support_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/storage_repository.dart';
import '../../domain/repositories/support_repository.dart';
import '../../domain/use_cases/open_support_link_use_case.dart';
import '../../domain/use_cases/refresh_storage_usage_use_case.dart';
import '../../domain/use_cases/set_accent_color_use_case.dart';
import '../../domain/use_cases/set_language_use_case.dart';
import '../../domain/use_cases/set_theme_style_use_case.dart';
import '../../domain/use_cases/watch_settings_use_case.dart';
import '../../domain/use_cases/watch_storage_usage_use_case.dart';

/// Registers the settings feature; it waits for Hive. The space taken is measured only in a browser.
void registerAndInitSettings() {
  // 1. data sources
  di.registerSingletonAsync<HiveSettingsService>(
    () => HiveSettingsService(storage: di<LocalStorageService>()).init(),
    dependsOn: <Type>[LocalStorageService],
  );
  di.registerLazySingleton<ExternalLinksDataSource>(UrlLauncherLinksDataSource.new);
  di.registerSingletonWithDependencies<StorageEstimateDataSource>(
    () => kIsWeb
        ? BrowserStorageEstimateDataSource(files: di<AppFilesDataSource>() as BrowserFilesDataSource)
        : const NoStorageEstimateDataSource(),
    dependsOn: <Type>[AppFilesDataSource],
  );

  // 2. repositories
  di.registerSingletonWithDependencies<SettingsRepository>(
    () => SettingsRepositoryImpl(store: di<HiveSettingsService>(), logger: di<Logger>()).init(),
    dependsOn: <Type>[HiveSettingsService],
    dispose: disposeResource,
  );
  di.registerLazySingleton<StorageRepository>(
    () => StorageRepositoryImpl(estimates: di<StorageEstimateDataSource>(), logger: di<Logger>()),
    dispose: disposeResource,
  );
  di.registerLazySingleton<SupportRepository>(
    () => SupportRepositoryImpl(links: di<ExternalLinksDataSource>(), logger: di<Logger>()),
  );

  // 3. use cases
  di.registerLazySingleton<WatchSettingsUseCase>(() => WatchSettingsUseCase(di<SettingsRepository>()));
  di.registerLazySingleton<SetLanguageUseCase>(() => SetLanguageUseCase(di<SettingsRepository>()));
  di.registerLazySingleton<SetThemeStyleUseCase>(() => SetThemeStyleUseCase(di<SettingsRepository>()));
  di.registerLazySingleton<SetAccentColorUseCase>(() => SetAccentColorUseCase(di<SettingsRepository>()));
  di.registerLazySingleton<WatchStorageUsageUseCase>(() => WatchStorageUsageUseCase(di<StorageRepository>()));
  di.registerLazySingleton<RefreshStorageUsageUseCase>(() => RefreshStorageUsageUseCase(di<StorageRepository>()));
  di.registerLazySingleton<OpenSupportLinkUseCase>(() => OpenSupportLinkUseCase(di<SupportRepository>()));
}
