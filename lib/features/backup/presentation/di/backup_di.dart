import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:logger/logger.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/system_files_data_source.dart';
import '../../../../core/presentation/di/core_di.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../../sync/domain/repositories/snapshot_repository.dart';
import '../../data/data_sources/backup_archive_data_source.dart';
import '../../data/data_sources/backup_data_source.dart';
import '../../data/data_sources/backup_data_source_mobile.dart';
import '../../data/data_sources/backup_data_source_web.dart';
import '../../data/data_sources/songbook_pdf_data_source.dart';
import '../../data/data_sources/songbook_picture_data_source.dart';
import '../../data/repositories/backup_repository_impl.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/use_cases/apply_import_use_case.dart';
import '../../domain/use_cases/cancel_import_use_case.dart';
import '../../domain/use_cases/export_songbook_use_case.dart';
import '../../domain/use_cases/export_songs_use_case.dart';
import '../../domain/use_cases/open_import_use_case.dart';
import '../../domain/use_cases/share_backup_use_case.dart';
import '../../domain/use_cases/watch_backup_status_use_case.dart';

/// Registers the backup feature; the repository waits for the snapshots of the library.
void registerAndInitBackup() {
  // 1. data sources
  di.registerLazySingleton<BackupDataSource>(_createDataSource);
  di.registerLazySingleton<SongbookPdfDataSource>(
    () => const SongbookPdfDataSource(pictures: SongbookPictureDataSource()),
  );
  di.registerLazySingleton<BackupArchiveDataSource>(() => BackupArchiveDataSource(files: di<AppFilesDataSource>()));

  // 2. repositories
  di.registerSingletonWithDependencies<BackupRepository>(
    () => BackupRepositoryImpl(
      snapshots: di<SnapshotRepository>(),
      dataSource: di<BackupDataSource>(),
      archive: di<BackupArchiveDataSource>(),
      system: di<SystemFilesDataSource>(),
      songs: di<SongRepository>(),
      songbook: di<SongbookPdfDataSource>(),
      logger: di<Logger>(),
    ),
    dependsOn: <Type>[SnapshotRepository, SongRepository],
    dispose: disposeResource,
  );

  // 3. use cases
  di.registerLazySingleton<ExportSongsUseCase>(() => ExportSongsUseCase(di<BackupRepository>()));
  di.registerLazySingleton<ExportSongbookUseCase>(() => ExportSongbookUseCase(di<BackupRepository>()));
  di.registerLazySingleton<OpenImportUseCase>(() => OpenImportUseCase(di<BackupRepository>()));
  di.registerLazySingleton<ApplyImportUseCase>(() => ApplyImportUseCase(di<BackupRepository>()));
  di.registerLazySingleton<CancelImportUseCase>(() => CancelImportUseCase(di<BackupRepository>()));
  di.registerLazySingleton<ShareBackupUseCase>(() => ShareBackupUseCase(di<BackupRepository>()));
  di.registerLazySingleton<WatchBackupStatusUseCase>(() => WatchBackupStatusUseCase(di<BackupRepository>()));
}

/// The file picker implementation of the current platform.
BackupDataSource _createDataSource() => kIsWeb ? BackupDataSourceWeb() : BackupDataSourceMobile();
