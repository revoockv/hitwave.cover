import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

import '../../data/data_sources/enhance_sample_service.dart';
import '../../data/repositories/enhance_sample_repository_impl.dart';
import '../../domain/repositories/enhance_sample_repository.dart';
import '../../domain/use_cases/play_enhance_sample_use_case.dart';
import '../../domain/use_cases/prepare_enhance_sample_use_case.dart';
import '../../domain/use_cases/watch_enhance_sample_preparing_use_case.dart';
import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/data_sources/local_storage_service.dart';
import '../../../../core/data/data_sources/system_files_data_source.dart';
import '../../../../core/presentation/di/core_di.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../../vocal_enhance/domain/repositories/vocal_enhance_repository.dart';
import '../../data/data_sources/audio_player_data_source.dart';
import '../../data/data_sources/browser_mp3_encoder_service.dart';
import '../../data/data_sources/browser_stereo_take_service.dart';
import '../../data/data_sources/hive_recording_preferences_service.dart';
import '../../data/data_sources/hive_recording_service.dart';
import '../../data/data_sources/just_audio_player_data_source.dart';
import '../../data/data_sources/mp3_encoder_service.dart';
import '../../data/data_sources/stereo_take_service.dart';
import '../../data/data_sources/record_recorder_data_source.dart';
import '../../data/data_sources/recorder_data_source.dart';
import '../../data/repositories/playback_repository_impl.dart';
import '../../data/repositories/recording_files_repository_impl.dart';
import '../../data/repositories/recording_preferences_repository_impl.dart';
import '../../data/repositories/recordings_repository_impl.dart';
import '../../domain/repositories/playback_repository.dart';
import '../../domain/repositories/recording_files_repository.dart';
import '../../domain/repositories/recording_preferences_repository.dart';
import '../../domain/repositories/recordings_repository.dart';
import '../../domain/use_cases/can_show_recording_in_folder_use_case.dart';
import '../../domain/use_cases/delete_all_recordings_use_case.dart';
import '../../domain/use_cases/delete_recording_use_case.dart';
import '../../domain/use_cases/enhance_recording_again_use_case.dart';
import '../../domain/use_cases/list_microphones_use_case.dart';
import '../../domain/use_cases/play_recording_use_case.dart';
import '../../domain/use_cases/share_recording_use_case.dart';
import '../../domain/use_cases/show_recording_in_folder_use_case.dart';
import '../../domain/use_cases/start_recording_use_case.dart';
import '../../domain/use_cases/stop_playback_use_case.dart';
import '../../domain/use_cases/stop_recording_use_case.dart';
import '../../domain/use_cases/toggle_playback_pause_use_case.dart';
import '../../domain/use_cases/update_recording_preferences_use_case.dart';
import '../../domain/use_cases/watch_playback_use_case.dart';
import '../../domain/use_cases/watch_enhancing_recording_use_case.dart';
import '../../domain/use_cases/watch_recorder_use_case.dart';
import '../../domain/use_cases/watch_recording_preferences_use_case.dart';
import '../../domain/use_cases/watch_recordings_use_case.dart';

/// Registers the recordings feature; the library waits for Hive and the song repository.
void registerAndInitRecordings() {
  // 1. data sources
  di.registerSingletonAsync<HiveRecordingService>(
    () => HiveRecordingService(storage: di<LocalStorageService>(), files: di<AppFilesDataSource>()).init(),
    dependsOn: <Type>[LocalStorageService, AppFilesDataSource],
  );
  di.registerSingletonAsync<HiveRecordingPreferencesService>(
    () => HiveRecordingPreferencesService(storage: di<LocalStorageService>()).init(),
    dependsOn: <Type>[LocalStorageService],
  );
  di.registerLazySingleton<RecorderDataSource>(RecordRecorderDataSource.new);
  di.registerLazySingleton<AudioPlayerDataSource>(() => JustAudioPlayerDataSource(files: di<AppFilesDataSource>()));
  di.registerLazySingleton<Mp3EncoderService>(
    () => kIsWeb
        ? BrowserMp3EncoderService(files: di<AppFilesDataSource>(), worker: di<AudioWorkerDataSource>())
        : Mp3EncoderService(),
  );
  di.registerLazySingleton<EnhanceSampleService>(() => EnhanceSampleService(files: di<AppFilesDataSource>()));
  di.registerLazySingleton<StereoTakeService>(
    () => kIsWeb
        ? BrowserStereoTakeService(files: di<AppFilesDataSource>(), worker: di<AudioWorkerDataSource>())
        : StereoTakeService(),
  );

  // 2. repositories
  di.registerSingletonAsync<RecordingsRepository>(
    () => RecordingsRepositoryImpl(
      store: di<HiveRecordingService>(),
      recorder: di<RecorderDataSource>(),
      engine: di<VocalEnhanceRepository>(),
      mp3: di<Mp3EncoderService>(),
      stereo: di<StereoTakeService>(),
      songs: di<SongRepository>(),
      logger: di<Logger>(),
    ).init(),
    dependsOn: <Type>[HiveRecordingService, SongRepository, VocalEnhanceRepository],
    dispose: disposeResource,
  );
  di.registerSingletonWithDependencies<RecordingPreferencesRepository>(
    () => RecordingPreferencesRepositoryImpl(store: di<HiveRecordingPreferencesService>(), logger: di<Logger>()).init(),
    dependsOn: <Type>[HiveRecordingPreferencesService],
    dispose: disposeResource,
  );
  di.registerLazySingleton<PlaybackRepository>(
    () => PlaybackRepositoryImpl(player: di<AudioPlayerDataSource>(), logger: di<Logger>()),
    dispose: disposeResource,
  );

  di.registerLazySingleton<EnhanceSampleRepository>(
    () => EnhanceSampleRepositoryImpl(
      files: di<EnhanceSampleService>(),
      engine: di<VocalEnhanceRepository>(),
      logger: di<Logger>(),
    ),
    dispose: disposeResource,
  );

  di.registerLazySingleton<RecordingFilesRepository>(
    () => RecordingFilesRepositoryImpl(
      system: di<SystemFilesDataSource>(),
      files: di<AppFilesDataSource>(),
      encoder: di<Mp3EncoderService>(),
      logger: di<Logger>(),
    ),
  );

  // 3. use cases
  di.registerLazySingleton<StartRecordingUseCase>(() => StartRecordingUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<ListMicrophonesUseCase>(() => ListMicrophonesUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<StopRecordingUseCase>(() => StopRecordingUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<EnhanceRecordingAgainUseCase>(
    () => EnhanceRecordingAgainUseCase(di<RecordingsRepository>()),
  );
  di.registerLazySingleton<DeleteRecordingUseCase>(() => DeleteRecordingUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<DeleteAllRecordingsUseCase>(() => DeleteAllRecordingsUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<WatchRecordingsUseCase>(() => WatchRecordingsUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<WatchRecorderUseCase>(() => WatchRecorderUseCase(di<RecordingsRepository>()));
  di.registerLazySingleton<WatchEnhancingRecordingUseCase>(
    () => WatchEnhancingRecordingUseCase(di<RecordingsRepository>()),
  );
  di.registerLazySingleton<PlayRecordingUseCase>(() => PlayRecordingUseCase(di<PlaybackRepository>()));
  di.registerLazySingleton<TogglePlaybackPauseUseCase>(() => TogglePlaybackPauseUseCase(di<PlaybackRepository>()));
  di.registerLazySingleton<StopPlaybackUseCase>(() => StopPlaybackUseCase(di<PlaybackRepository>()));
  di.registerLazySingleton<WatchPlaybackUseCase>(() => WatchPlaybackUseCase(di<PlaybackRepository>()));
  di.registerLazySingleton<PlayEnhanceSampleUseCase>(() => PlayEnhanceSampleUseCase(di<PlaybackRepository>()));
  di.registerLazySingleton<PrepareEnhanceSampleUseCase>(
    () => PrepareEnhanceSampleUseCase(di<EnhanceSampleRepository>()),
  );
  di.registerLazySingleton<WatchEnhanceSamplePreparingUseCase>(
    () => WatchEnhanceSamplePreparingUseCase(di<EnhanceSampleRepository>()),
  );
  di.registerLazySingleton<WatchRecordingPreferencesUseCase>(
    () => WatchRecordingPreferencesUseCase(di<RecordingPreferencesRepository>()),
  );
  di.registerLazySingleton<UpdateRecordingPreferencesUseCase>(
    () => UpdateRecordingPreferencesUseCase(di<RecordingPreferencesRepository>()),
  );
  di.registerLazySingleton<ShareRecordingUseCase>(() => ShareRecordingUseCase(di<RecordingFilesRepository>()));
  di.registerLazySingleton<ShowRecordingInFolderUseCase>(
    () => ShowRecordingInFolderUseCase(di<RecordingFilesRepository>()),
  );
  di.registerLazySingleton<CanShowRecordingInFolderUseCase>(
    () => CanShowRecordingInFolderUseCase(di<RecordingFilesRepository>()),
  );
}
