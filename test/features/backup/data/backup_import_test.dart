import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/disk_files_data_source.dart';
import 'package:hitwave.cover/core/data/data_sources/local_storage_service.dart';
import 'package:hitwave.cover/core/data/data_sources/system_files_data_source.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/backup_archive_data_source.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/backup_data_source.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/songbook_pdf_data_source.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/songbook_picture_data_source.dart';
import 'package:hitwave.cover/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:hitwave.cover/features/backup/domain/entities/backup_failure.dart';
import 'package:hitwave.cover/features/backup/domain/entities/import_review.dart';
import 'package:hitwave.cover/features/backup/domain/entities/songbook_labels.dart';
import 'package:hitwave.cover/features/history/domain/entities/usage_history.dart';
import 'package:hitwave.cover/features/practice/domain/entities/practice_session.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording.dart';
import 'package:hitwave.cover/features/song/domain/entities/song.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/hive_sync_tombstone_service.dart';
import 'package:hitwave.cover/features/sync/data/models/sync_song_key_model.dart';
import 'package:hitwave.cover/features/sync/data/repositories/library_merger.dart';
import 'package:hitwave.cover/features/sync/data/repositories/snapshot_repository_impl.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_change.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_summary.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:logger/logger.dart';

import '../../sync/fakes.dart';

/// Exports into [folder] and gives [file] to the import.
final class FakePicker implements BackupDataSource {
  final String folder;
  PickedBackupFile? file;

  FakePicker(this.folder);

  @override
  bool get supportsDirectorySelection => true;

  @override
  Future<String?> pickExportDirectory(String title) async => folder;

  @override
  Future<PickedBackupFile?> pickBackupFile() async => file;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// One device with its library and its backups.
final class Device {
  final FakeSongs songs;
  final FakeRecordings recordings;
  final FakePractice practice;
  final FakeHistory history;
  final HiveSyncTombstoneService tombstones;
  final FakePicker picker;
  final BackupRepositoryImpl backup;

  Device._(this.songs, this.recordings, this.practice, this.history, this.tombstones, this.picker, this.backup);

  static Future<Device> create(
    String name,
    Directory root, {
    List<Song> songs = const <Song>[],
    List<PracticeSession> sessions = const <PracticeSession>[],
    UsageHistory? history,
  }) async {
    final FakeSongs fakeSongs = FakeSongs(songs);
    final FakeRecordings recordings = FakeRecordings(await Directory('${root.path}/$name').create());
    final FakePractice practice = FakePractice(sessions);
    final FakeHistory fakeHistory = FakeHistory(history ?? UsageHistory.empty);
    final HiveSyncTombstoneService tombstones = await HiveSyncTombstoneService(
      storage: LocalStorageService(),
      boxName: 'tombstones_$name',
    ).init();
    final FakePicker picker = FakePicker((await Directory('${root.path}/${name}_export').create()).path);
    final Logger logger = Logger(level: Level.off);
    final BackupRepositoryImpl backup = BackupRepositoryImpl(
      snapshots: SnapshotRepositoryImpl(
        merger: LibraryMerger(
          songs: fakeSongs,
          recordings: recordings,
          practice: practice,
          history: fakeHistory,
          tombstones: tombstones,
          files: const DiskFilesDataSource(),
        ),
        recordings: recordings,
        files: const DiskFilesDataSource(),
        logger: logger,
      ),
      dataSource: picker,
      archive: BackupArchiveDataSource(),
      system: SystemFilesDataSource(),
      songs: fakeSongs,
      songbook: const SongbookPdfDataSource(pictures: SongbookPictureDataSource()),
      logger: logger,
    );
    return Device._(fakeSongs, recordings, practice, fakeHistory, tombstones, picker, backup);
  }

  /// Exports the library and gives the file to [other].
  Future<File> exportTo(Device other, {required bool withTakes}) async {
    expect((await backup.exportSongs(includeRecordings: withTakes, pickerTitle: '')).isSuccess, isTrue);
    final File file = File('${picker.folder}/backup.${withTakes ? 'zip' : 'json'}');
    expect(file.existsSync(), isTrue);
    other.picker.file = PickedBackupFile(name: file.uri.pathSegments.last, path: file.path, bytes: null);
    return file;
  }

  Future<List<SyncChange>> open() async {
    final Result<ImportReview?, BackupFailure> result = await backup.openImport();
    return (result as SuccessResult<ImportReview?, BackupFailure>).value!.changes;
  }

  Future<SyncSummary> apply(Iterable<SyncChange> chosen) async {
    final Result<SyncSummary, BackupFailure> result = await backup.applyImport(<String>{
      for (final SyncChange change in chosen) change.id,
    });
    return (result as SuccessResult<SyncSummary, BackupFailure>).value;
  }

  void pickText(String text) =>
      picker.file = PickedBackupFile(name: 'backup.json', path: null, bytes: utf8.encode(text));

  String lyricsOf(String name) => songs.songs.value.singleWhere((Song s) => s.name == name).lyrics;
}

bool ticked(SyncChange change) => change.chosenFirst;

/// A backup as version 1.3.0 wrote it.
String oldBackup({List<Map<String, dynamic>> recordings = const <Map<String, dynamic>>[]}) =>
    jsonEncode(<String, dynamic>{
      'version': '1.1',
      'exportedAt': DateTime(2026, 11, 16).toIso8601String(),
      'songs': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'b1',
          'author': 'The Beatles',
          'name': 'Blackbird',
          'album': null,
          'lyrics': 'new words',
          'coverIds': const <String>[],
        },
        <String, dynamic>{'id': 'b2', 'author': 'Elvis', 'name': 'Devil in disguise', 'lyrics': 'elvis words'},
      ],
      if (recordings.isNotEmpty) 'recordings': recordings,
    });

Map<String, dynamic> oldRecording(String id, DateTime at) => <String, dynamic>{
  'songId': 'b1',
  'recordedAt': at.toIso8601String(),
  'durationSeconds': 30,
  'keptFromSeconds': 0,
  'keptToSeconds': null,
  'rawFile': 'recordings/${id}_raw.wav',
  'enhancedFile': null,
};

void main() {
  // The songbook reads its fonts from the assets.
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('hitwave_backup_test');
    Hive.init(root.path);
  });

  tearDown(() async {
    await Hive.close();
    await root.delete(recursive: true);
  });

  test('a backup with takes moves everything to an empty device', () async {
    final Device from = await Device.create(
      'from',
      root,
      songs: <Song>[song('a', 'Kalush', 'Stefania', lyrics: 'mamo')],
      sessions: <PracticeSession>[session('p', 'a')],
      history: UsageHistory(
        songsOpened: <UsageTime>[UsageTime(id: 'a', at: DateTime(2026, 12))],
        coversPlayed: <UsageTime>[UsageTime(id: 'c', at: DateTime(2026, 12, 2))],
      ),
    );
    from.recordings.add('c', 'a', enhanced: true);
    final Device to = await Device.create('to', root);
    await from.exportTo(to, withTakes: true);

    final List<SyncChange> changes = await to.open();
    expect(changes.map((SyncChange c) => (c.subject, c.direction, c.chosenFirst)), <(SyncSubject, SyncDirection, bool)>[
      (SyncSubject.song, SyncDirection.toHere, true),
      (SyncSubject.practice, SyncDirection.toHere, true),
      (SyncSubject.songsOpened, SyncDirection.toHere, true),
      (SyncSubject.coversPlayed, SyncDirection.toHere, true),
    ]);
    expect(to.songs.songs.value, isEmpty);

    final SyncSummary summary = await to.apply(changes);

    expect((summary.songsReceived, summary.coversReceived, summary.sessionsReceived), (1, 1, 1));
    expect(to.lyricsOf('Stefania'), 'mamo');
    final Recording take = to.recordings.recordings.value.single;
    expect((take.id, take.songId), ('c', 'new-1'));
    expect(File(take.rawPath).readAsBytesSync(), <int>[1, 2, 3]);
    expect(File(take.enhancedPath!).readAsBytesSync(), <int>[4, 5]);
    expect(to.practice.sessions.value.single.songId, 'new-1');
    expect(to.history.history.value.songOpenedAt('new-1'), DateTime(2026, 12));
    expect(to.history.history.value.coverPlayedAt('c'), DateTime(2026, 12, 2));

    // The same file has nothing more to offer, and the device it came from was not touched.
    expect(await to.open(), isEmpty);
    expect(File(from.recordings.recordings.value.single.rawPath).existsSync(), isTrue);
  });

  test('only what is ticked is taken; replacing and deleting are offered unticked', () async {
    final Device from = await Device.create(
      'from',
      root,
      songs: <Song>[
        song('a1', 'A', 'Edited', lyrics: 'file words'),
        song('a2', 'B', 'New'),
        song('a3', 'C', 'Also new'),
        song('a4', 'D', 'Gone there'),
      ],
    );
    await from.tombstones.putSong(const SyncSongKeyModel(author: 'D', name: 'Gone there'));
    from.songs.songs.value = from.songs.songs.value.take(3).toList();
    final Device to = await Device.create(
      'to',
      root,
      songs: <Song>[
        song('b1', 'a ', 'EDITED', lyrics: 'my words'),
        song('b4', 'D', 'Gone there'),
        song('b5', 'E', 'Only here'),
      ],
    );
    await from.exportTo(to, withTakes: false);

    final List<SyncChange> changes = await to.open();
    expect(changes.every((SyncChange c) => c.direction == SyncDirection.toHere), isTrue);
    expect(changes.map((SyncChange c) => (c.kind, c.chosenFirst)), <(SyncChangeKind, bool)>[
      (SyncChangeKind.update, false),
      (SyncChangeKind.add, true),
      (SyncChangeKind.add, true),
      (SyncChangeKind.delete, false),
    ]);

    await to.apply(<SyncChange>[changes[1]]);
    expect(to.songs.songs.value.map((Song s) => s.name), <String>['EDITED', 'Gone there', 'Only here', 'New']);
    expect(to.lyricsOf('EDITED'), 'my words');

    final List<SyncChange> rest = await to.open();
    final SyncSummary summary = await to.apply(rest.where((SyncChange c) => c.kind != SyncChangeKind.add));
    expect((summary.songsReceived, summary.updatedHere, summary.deletedHere), (0, 1, 1));
    expect(to.lyricsOf('Edited'), 'file words');
    expect(to.songs.songs.value.map((Song s) => s.name), <String>['Edited', 'Only here', 'New']);
  });

  test('what was deleted here comes back from a backup, ticked at first', () async {
    final Device from = await Device.create('from', root, songs: <Song>[song('a', 'A', 'Lost')]);
    final Device to = await Device.create('to', root);
    await to.tombstones.putSong(const SyncSongKeyModel(author: 'A', name: 'Lost'));
    await from.exportTo(to, withTakes: false);

    final List<SyncChange> changes = await to.open();
    expect((changes.single.restores, changes.single.chosenFirst), (true, true));
    await to.apply(changes.where(ticked));

    expect(to.songs.songs.value.single.name, 'Lost');
    expect(to.tombstones.deletedSongs(), isEmpty);
  });

  test('a backup of version 1.3.0 opens; a take that is already here is not offered again', () async {
    final DateTime old = DateTime(2026, 11, 12, 9);
    final File raw = File('${root.path}/raw.wav')..writeAsBytesSync(<int>[7]);
    final String zip = '${root.path}/backup.zip';
    await BackupArchiveDataSource().writeZip(
      path: zip,
      json: oldBackup(
        recordings: <Map<String, dynamic>>[
          oldRecording('old', old),
          oldRecording('fresh', DateTime(2026, 11, 13)),
          oldRecording('lost', DateTime(2026, 11, 14)),
        ],
      ),
      files: <String, String>{'recordings/old_raw.wav': raw.path, 'recordings/fresh_raw.wav': raw.path},
    );
    final Device to = await Device.create('to', root, songs: <Song>[song('s', 'the beatles', 'blackbird')]);
    to.recordings.add('mine', 's', enhanced: false); // the take `old`, imported by an older version under a new id
    to.picker.file = PickedBackupFile(name: 'backup.zip', path: zip, bytes: null);

    final List<SyncChange> changes = await to.open();
    expect(changes.map((SyncChange c) => (c.subject, c.kind)), <(SyncSubject, SyncChangeKind)>[
      (SyncSubject.song, SyncChangeKind.update),
      (SyncSubject.song, SyncChangeKind.add),
      (SyncSubject.cover, SyncChangeKind.add),
    ]);
    await to.apply(changes);

    expect(to.lyricsOf('Blackbird'), 'new words');
    expect(to.recordings.recordings.value.map((Recording r) => (r.id, r.songId)), <(String, String)>[
      ('mine', 's'),
      ('fresh', 's'),
    ]);
  });

  test('a JSON kept once more as a text opens', () async {
    final Device to = await Device.create('to', root);
    to.pickText(jsonEncode(oldBackup()));
    expect(await to.open(), hasLength(2));
  });

  test('a file that is not a backup, and one whose take leads out of the folder, are refused', () async {
    final Device to = await Device.create('to', root);
    for (final String text in <String>[
      'not json',
      '{"songs": 5}',
      '[1, 2]',
      oldBackup(recordings: <Map<String, dynamic>>[oldRecording('../../secret', DateTime(2026))]),
    ]) {
      to.pickText(text);
      final Result<ImportReview?, BackupFailure> result = await to.backup.openImport();
      expect((result as FailureResult<ImportReview?, BackupFailure>).failure, BackupFailure.notABackup, reason: text);
    }
  });

  test('a cancelled import takes nothing and cannot be applied after', () async {
    final Device to = await Device.create('to', root);
    to.pickText(oldBackup());
    final List<SyncChange> changes = await to.open();
    await to.backup.cancelImport();

    expect((await to.backup.applyImport(<String>{changes.first.id})).isFailure, isTrue);
    expect(to.songs.songs.value, isEmpty);
  });

  test('the songbook PDF is saved in the picked folder; an empty library has none', () async {
    final Device empty = await Device.create('empty', root);
    expect(
      await empty.backup.exportSongbook(labels: _labels, pickerTitle: ''),
      isA<FailureResult<void, BackupFailure>>().having(
        (FailureResult<void, BackupFailure> result) => result.failure,
        'failure',
        BackupFailure.noSongs,
      ),
    );
    final Device device = await Device.create(
      'book',
      root,
      songs: <Song>[
        song('a', 'Kalush', 'Stefania', lyrics: 'Am   C\nмамо'),
        song('b', 'Okean Elzy', 'Obijmy'),
      ],
    );
    expect(
      await device.backup.exportSongbook(labels: _labels, pickerTitle: ''),
      isA<SuccessResult<void, BackupFailure>>(),
    );
    final List<File> saved = Directory(device.picker.folder).listSync().whereType<File>().toList();
    expect(saved, hasLength(1));
    expect(saved.single.path, matches(RegExp(r'hitwave_cover_songbook_\d{4}-\d{2}-\d{2}\.pdf$')));
    expect(ascii.decode(saved.single.readAsBytesSync().sublist(0, 5)), '%PDF-');
  });
}

const SongbookLabels _labels = SongbookLabels(title: 'Songbook', contents: 'Contents', subtitle: 'Songs: 2');
