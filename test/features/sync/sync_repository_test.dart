import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/local_storage_service.dart';
import 'package:hitwave.cover/features/history/domain/entities/usage_history.dart';
import 'package:hitwave.cover/features/practice/domain/entities/practice_session.dart';
import 'package:hitwave.cover/features/recordings/domain/entities/recording.dart';
import 'package:hitwave.cover/features/song/domain/entities/song.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/hive_sync_tombstone_service.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/sync_client_data_source.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/sync_server_data_source.dart';
import 'package:hitwave.cover/features/sync/data/models/sync_offer_model.dart';
import 'package:hitwave.cover/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_change.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_state.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:logger/logger.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_failure.dart';
import 'package:hitwave.cover/features/sync/domain/entities/song_difference.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_step.dart';

import 'package:hitwave.cover/core/data/data_sources/disk_files_data_source.dart';
import 'package:hitwave.cover/features/sync/data/repositories/library_merger.dart';
import 'fakes.dart';

/// One device: its data and its sync repository.
final class Device {
  final FakeSongs songs;
  final FakeRecordings recordings;
  final FakePractice practice;
  final FakeHistory history;
  final SyncRepositoryImpl sync;

  Device._(this.songs, this.recordings, this.practice, this.history, this.sync);

  static Future<Device> create({
    required String name,
    required List<Song> songs,
    required Directory root,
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
    final SyncRepositoryImpl sync = SyncRepositoryImpl(
      songs: fakeSongs,
      recordings: recordings,
      merger: LibraryMerger(
        songs: fakeSongs,
        recordings: recordings,
        practice: practice,
        history: fakeHistory,
        tombstones: tombstones,
        files: const DiskFilesDataSource(),
      ),
      tombstones: tombstones,
      server: SyncServerDataSource(includeLoopback: true),
      client: SyncClientDataSource(deviceName: name),
      logger: Logger(level: Level.off),
      deviceName: name,
    ).init();
    return Device._(fakeSongs, recordings, practice, fakeHistory, sync);
  }

  /// Hosts a synchronisation and lets [guest] scan its code.
  Future<void> hostFor(Device guest) async {
    await sync.stopSync();
    await guest.sync.stopSync();
    expect((await sync.startHosting()).isSuccess, isTrue);
    expect((await guest.sync.syncWith((sync.watchSyncState().value as HostingSyncState).code)).isSuccess, isTrue);
  }

  /// The changes [guest] waits to be chosen.
  static List<SyncChange> changesOf(Device guest) => (guest.sync.watchSyncState().value as ReviewSyncState).changes;

  List<String> get songNames => songs.songs.value.map((Song s) => s.name).toList();

  List<String> get coverIds => recordings.recordings.value.map((Recording r) => r.id).toList();
}

/// Lets the deletion listeners write their tombstones.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

/// Waits (up to 5 s) until [condition] holds; a busy machine may need more than [settle].
Future<void> until(bool Function() condition) async {
  for (int i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// A host with a version before 1.4, made of a new one: its snapshot says nothing of FLAC and names the takes WAV, and
/// it notes the names of the files it gets and the snapshot it is sent.
final class OldHost implements SyncHostHandler {
  final SyncRepositoryImpl inner;
  final List<String> received = <String>[];
  String? sentJson;

  OldHost(this.inner);

  @override
  Future<String> snapshot() async {
    final Map<String, dynamic> json = jsonDecode(await inner.snapshot()) as Map<String, dynamic>..remove('flac');
    for (final dynamic recording in json['recordings'] as List<dynamic>) {
      final Map<String, dynamic> map = recording as Map<String, dynamic>;
      for (final String field in <String>['rawFile', 'enhancedFile']) {
        map[field] = (map[field] as String?)?.replaceFirst('.flac', '.wav');
      }
    }
    return jsonEncode(json);
  }

  @override
  Future<String?> filePath(String name) => inner.filePath(name);

  @override
  Future<void> receiveFile(String name, Stream<List<int>> data) {
    received.add(name);
    return inner.receiveFile(name, data);
  }

  @override
  Future<String> receiveSnapshot({required String json, required String receivedJson}) {
    sentJson = json;
    return inner.receiveSnapshot(json: json, receivedJson: receivedJson);
  }

  @override
  void onConnected(String deviceName) => inner.onConnected(deviceName);

  @override
  void onPeerProgress(String step) => inner.onPeerProgress(step);

  @override
  void onPeerFailed(String message) => inner.onPeerFailed(message);
}

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('hitwave_sync_test');
    Hive.init(root.path);
  });

  tearDown(() async {
    await Hive.close();
    await root.delete(recursive: true);
  });

  test('two devices exchange what each misses and match songs by artist and name', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('a1', 'Океан Ельзи', 'Обійми')],
      sessions: <PracticeSession>[session('sa', 'a1')],
      history: UsageHistory(
        songsOpened: <UsageTime>[UsageTime(id: 'a1', at: DateTime(2026, 11, 12))],
      ),
    );
    host.recordings.add('ra', 'a1', enhanced: true);
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('b1', ' океан ельзи', 'ОБІЙМИ '), song('b2', 'Kalush', 'Stefania')],
      sessions: <PracticeSession>[session('sb', 'b2')],
    );
    guest.recordings.add('rb', 'b2', enhanced: false);

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    expect(
      changes.map((SyncChange c) => (c.direction, c.kind, c.subject, c.count)),
      <(SyncDirection, SyncChangeKind, SyncSubject, int)>[
        (SyncDirection.toHere, SyncChangeKind.add, SyncSubject.cover, 0),
        (SyncDirection.toHere, SyncChangeKind.add, SyncSubject.practice, 1),
        (SyncDirection.toHere, SyncChangeKind.add, SyncSubject.songsOpened, 1),
        (SyncDirection.toThere, SyncChangeKind.add, SyncSubject.song, 1),
        (SyncDirection.toThere, SyncChangeKind.add, SyncSubject.practice, 1),
      ],
    );
    expect(changes.every((SyncChange c) => c.chosenFirst), isTrue);
    await guest.sync.applyChanges(changes.map((SyncChange c) => c.id).toSet());

    // The guest got the cover and the session of the host's song, which it already had.
    expect(guest.songs.songs.value.length, 2);
    final Recording received = guest.recordings.recordings.value.singleWhere((Recording r) => r.id == 'ra');
    expect(received.songId, 'b1');
    expect(File(received.rawPath).readAsBytesSync(), <int>[1, 2, 3]);
    expect(File(received.enhancedPath!).readAsBytesSync(), <int>[4, 5]);
    expect(guest.practice.sessions.value.map((PracticeSession s) => s.songId), containsAll(<String>['b1', 'b2']));
    expect(guest.history.history.value.songsOpened.map((UsageTime time) => time.id), <String>['b1']);

    // The host got the song it missed, with its cover and session.
    expect(host.songNames, <String>['Обійми', 'Stefania']);
    final Recording sent = host.recordings.recordings.value.singleWhere((Recording r) => r.id == 'rb');
    expect(sent.songId, 'new-1');
    expect(sent.enhancedPath, isNull);
    expect(host.practice.sessions.value.singleWhere((PracticeSession s) => s.id == 'sb').songId, 'new-1');

    final DoneSyncState guestDone = guest.sync.watchSyncState().value as DoneSyncState;
    expect(guestDone.summary.songsReceived, 0);
    expect(guestDone.summary.coversReceived, 1);
    expect(guestDone.summary.songsSent, 1);
    expect(guestDone.summary.coversSent, 1);
    final DoneSyncState hostDone = host.sync.watchSyncState().value as DoneSyncState;
    expect(hostDone.summary.songsReceived, 1);
    expect(hostDone.summary.coversSent, 1);

    // A second run adds nothing new and finds no conflicts.
    await host.hostFor(guest);
    final DoneSyncState again = guest.sync.watchSyncState().value as DoneSyncState;
    expect(again.summary.coversReceived + again.summary.coversSent + again.summary.songsSent, 0);
    await host.sync.stopSync();
  });

  test('a deletion on one device is offered to the other, ticked; it removes it there too', () async {
    List<Song> both() => <Song>[song('s', 'A', 'Kept'), song('t', 'B', 'Doomed')];
    final Device host = await Device.create(name: 'host', root: root, songs: both());
    final Device guest = await Device.create(name: 'guest', root: root, songs: both());
    host.recordings.add('c', 's', enhanced: true);
    guest.recordings.add('c', 's', enhanced: true);

    await host.songs.deleteSong(songId: 't'); // deleted on the host
    await guest.recordings.deleteRecording('c'); // deleted on the guest
    await settle();

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    expect(
      changes.map((SyncChange c) => (c.direction, c.kind, c.subject, c.restores, c.chosenFirst)),
      <(SyncDirection, SyncChangeKind, SyncSubject, bool, bool)>[
        (SyncDirection.toHere, SyncChangeKind.delete, SyncSubject.song, false, true),
        (SyncDirection.toHere, SyncChangeKind.add, SyncSubject.cover, true, false),
        (SyncDirection.toThere, SyncChangeKind.add, SyncSubject.song, true, false),
        (SyncDirection.toThere, SyncChangeKind.delete, SyncSubject.cover, false, true),
      ],
    );
    expect(changes[0].excludes, changes[2].id);
    expect(changes[3].excludes, changes[1].id);
    expect(host.sync.watchSyncState().value, isNot(isA<DoneSyncState>()));

    expect((await guest.sync.applyChanges(<String>{changes[0].id, changes[3].id})).isSuccess, isTrue);

    expect(guest.songNames, <String>['Kept']);
    expect(host.coverIds, isEmpty);
    final DoneSyncState done = guest.sync.watchSyncState().value as DoneSyncState;
    expect(done.summary.deletedHere, 1);
    expect(done.summary.deletedThere, 1);

    // Both now remember the deletions: nothing to ask the next time.
    await settle();
    await host.hostFor(guest);
    expect(guest.sync.watchSyncState().value, isA<DoneSyncState>());
    await host.sync.stopSync();
  });

  test('"bring back" restores a deleted song and a changed song can take the other version', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[
        song('u', 'C', 'Lost'),
        song('v', 'D', 'Edited', lyrics: 'new words'),
      ],
    );
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[
        song('u2', 'C', 'Lost'),
        song('v2', 'D', 'Edited', lyrics: 'old words'),
      ],
    );
    guest.recordings.add('cu', 'u2', enhanced: false);
    await host.songs.deleteSong(songId: 'u');
    await settle();

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    final SyncChange restore = changes.singleWhere((SyncChange c) => c.restores);
    expect((restore.direction, restore.count), (SyncDirection.toThere, 1));
    final SyncChange take = changes.singleWhere(
      (SyncChange c) => c.kind == SyncChangeKind.update && c.direction == SyncDirection.toHere,
    );
    expect(take.differences, contains(SongDifference.lyrics));
    expect(take.chosenFirst, isFalse);

    await guest.sync.applyChanges(<String>{restore.id, take.id});

    expect(host.songNames, containsAll(<String>['Lost', 'Edited']));
    expect(host.coverIds, <String>['cu']);
    expect(guest.songs.songs.value.singleWhere((Song s) => s.name == 'Edited').lyrics, 'new words');

    // The host forgot the deletion: no conflict any more.
    await host.hostFor(guest);
    expect(guest.sync.watchSyncState().value, isA<DoneSyncState>());
    await host.sync.stopSync();
  });

  test('the host shows who connected and what it does; a cancel there is a failure here', () async {
    final Device host = await Device.create(name: 'mac', root: root, songs: <Song>[song('s', 'A', 'Gone')]);
    final Device guest = await Device.create(name: 'pixel', root: root, songs: <Song>[song('s2', 'A', 'Gone')]);
    await host.songs.deleteSong(songId: 's');
    await settle();

    await host.hostFor(guest);
    expect(guest.sync.watchSyncState().value, isA<ReviewSyncState>());
    expect((guest.sync.watchSyncState().value as ReviewSyncState).peerName, 'mac');
    await until(
      () => switch (host.sync.watchSyncState().value) {
        SyncingSyncState(:final SyncStep step) => step == SyncStep.choosing,
        _ => false,
      },
    );
    final SyncingSyncState waiting = host.sync.watchSyncState().value as SyncingSyncState;
    expect(waiting.peerName, '«pixel»');
    expect(waiting.step, SyncStep.choosing);

    await guest.sync.stopSync();
    final FailedSyncState failed = host.sync.watchSyncState().value as FailedSyncState;
    expect(failed.failure, SyncFailure.peerStopped);
    expect(failed.peerFailure, SyncFailure.cancelled);
    expect(guest.songNames, <String>['Gone']);
  });

  test('changes left unticked are not made, and are offered again the next time', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('h', 'A', 'Shared')],
      sessions: <PracticeSession>[session('sh', 'h')],
    );
    host.recordings.add('ch', 'h', enhanced: true);
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('g', 'A', 'Shared'), song('n', 'B', 'Only here')],
    );

    await host.hostFor(guest);
    expect(Device.changesOf(guest), hasLength(3)); // the cover and the session here, the song there
    await guest.sync.applyChanges(const <String>{});

    expect(guest.coverIds, isEmpty);
    expect(guest.practice.sessions.value, isEmpty);
    expect(host.songNames, <String>['Shared']);

    await host.hostFor(guest);
    expect(Device.changesOf(guest), hasLength(3));
    await guest.sync.stopSync();
    await host.sync.stopSync();
  });

  test('statistics are chosen song by song, alone, and with the song they need', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('h1', 'A', 'Shared'), song('h2', 'B', 'Other'), song('h3', 'C', 'New')],
      sessions: <PracticeSession>[session('s1', 'h1'), session('s2', 'h1'), session('s3', 'h2'), session('s4', 'h3')],
    );
    host.recordings.add('c', 'h1', enhanced: false);
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('g1', 'A', 'Shared'), song('g2', 'B', 'Other')],
    );

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    final List<SyncChange> practice = changes.where((SyncChange c) => c.subject == SyncSubject.practice).toList();
    expect(practice.map((SyncChange c) => (c.songTitle, c.count, c.practiceTime.inMinutes)), <(String, int, int)>[
      ('A — Shared', 2, 10),
      ('B — Other', 1, 5),
      ('C — New', 1, 5),
    ]);
    final SyncChange newSong = changes.singleWhere((SyncChange c) => c.subject == SyncSubject.song);
    expect(practice.map((SyncChange c) => c.requires), <String?>[null, null, newSong.id]);

    await guest.sync.applyChanges(<String>{practice.first.id});

    expect(guest.practice.sessions.value.map((PracticeSession s) => (s.id, s.songId)), <(String, String)>[
      ('s1', 'g1'),
      ('s2', 'g1'),
    ]);
    expect(guest.songNames, <String>['Shared', 'Other']);
    expect(guest.coverIds, isEmpty);
    await host.sync.stopSync();
  });

  test('statistics not ticked are not sent to the other device either', () async {
    final Device host = await Device.create(name: 'host', root: root, songs: <Song>[song('h', 'A', 'One')]);
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('g', 'A', 'One'), song('g2', 'B', 'Two')],
      sessions: <PracticeSession>[session('s1', 'g'), session('s2', 'g2')],
    );

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    final SyncChange unticked = changes.singleWhere(
      (SyncChange c) => c.subject == SyncSubject.practice && c.songTitle == 'A — One',
    );
    await guest.sync.applyChanges(<String>{
      for (final SyncChange c in changes)
        if (c.id != unticked.id) c.id,
    });

    expect(host.practice.sessions.value.map((PracticeSession s) => s.id), <String>['s2']);
    await host.sync.stopSync();
  });

  test('deleted practice is offered unticked and comes back only when ticked, on either device', () async {
    List<PracticeSession> both(String songId) => <PracticeSession>[session('x', songId), session('y', songId)];
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('h', 'A', 'One')],
      sessions: both('h'),
    );
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('g', 'A', 'One')],
      sessions: both('g'),
    );
    await host.practice.deleteSession('x');
    await guest.practice.deleteSession('y');

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    expect(changes.map((SyncChange c) => (c.direction, c.restores, c.chosenFirst)), <(SyncDirection, bool, bool)>[
      (SyncDirection.toHere, true, false),
      (SyncDirection.toThere, true, false),
    ]);
    await guest.sync.applyChanges(const <String>{});
    expect(guest.practice.sessions.value.map((PracticeSession s) => s.id), <String>['x']);
    expect(host.practice.sessions.value.map((PracticeSession s) => s.id), <String>['y']);

    await host.hostFor(guest);
    await guest.sync.applyChanges(changes.map((SyncChange c) => c.id).toSet());
    expect(guest.practice.sessions.value.map((PracticeSession s) => s.id).toSet(), <String>{'x', 'y'});
    expect(host.practice.sessions.value.map((PracticeSession s) => s.id).toSet(), <String>{'x', 'y'});

    await host.hostFor(guest);
    expect(guest.sync.watchSyncState().value, isA<DoneSyncState>());
    await host.sync.stopSync();
  });

  test('the history is chosen too: openings and playbacks apart, only the later ones', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('h', 'A', 'One'), song('h2', 'B', 'Two')],
      history: UsageHistory(
        songsOpened: <UsageTime>[
          UsageTime(id: 'h', at: DateTime(2026, 12)),
          UsageTime(id: 'h2', at: DateTime(2026, 10)),
        ],
        coversPlayed: <UsageTime>[UsageTime(id: 'c', at: DateTime(2026, 12))],
      ),
    );
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('g', 'A', 'One'), song('g2', 'B', 'Two')],
      history: UsageHistory(
        songsOpened: <UsageTime>[
          UsageTime(id: 'g', at: DateTime(2026, 11)),
          UsageTime(id: 'g2', at: DateTime(2026, 11)),
        ],
      ),
    );
    host.recordings.add('c', 'h', enhanced: false);
    guest.recordings.add('c', 'g', enhanced: false);

    await host.hostFor(guest);
    final List<SyncChange> changes = Device.changesOf(guest);
    expect(changes.map((SyncChange c) => (c.direction, c.subject, c.count)), <(SyncDirection, SyncSubject, int)>[
      (SyncDirection.toHere, SyncSubject.songsOpened, 1),
      (SyncDirection.toHere, SyncSubject.coversPlayed, 1),
      (SyncDirection.toThere, SyncSubject.songsOpened, 1),
    ]);

    await guest.sync.applyChanges(<String>{changes[1].id});

    expect(guest.history.history.value.coverPlayedAt('c'), DateTime(2026, 12));
    expect(guest.history.history.value.songOpenedAt('g'), DateTime(2026, 11));
    expect(host.history.history.value.songOpenedAt('h2'), DateTime(2026, 10));
    await host.sync.stopSync();
  });

  test('a song differing only in speed or line endings is no change', () async {
    final Device host = await Device.create(
      name: 'host',
      root: root,
      songs: <Song>[song('s', 'A', 'Same', lyrics: 'one\r\ntwo  \n', speed: 2)],
    );
    final Device guest = await Device.create(
      name: 'guest',
      root: root,
      songs: <Song>[song('s2', 'A', 'Same', lyrics: 'one\ntwo', speed: 5)],
    );

    await host.hostFor(guest);

    expect(guest.sync.watchSyncState().value, isA<DoneSyncState>());
    await host.sync.stopSync();
  });

  test('FLAC takes go as FLAC between two devices of this version', () async {
    final Device host = await Device.create(name: 'host', root: root, songs: <Song>[song('a1', 'A', 'One')]);
    host.recordings.add('rf', 'a1', enhanced: true, flac: true);
    final Device guest = await Device.create(name: 'guest', root: root, songs: <Song>[song('b1', 'B', 'Two')]);
    guest.recordings.add('rg', 'b1', enhanced: false, flac: true);

    await host.hostFor(guest);
    await guest.sync.applyChanges(Device.changesOf(guest).map((SyncChange c) => c.id).toSet());

    final Recording received = guest.recordings.recordings.value.singleWhere((Recording r) => r.id == 'rf');
    expect(received.rawPath, endsWith('rf_raw.flac'));
    expect(received.enhancedPath, endsWith('rf_enhanced.flac'));
    expect(File(received.rawPath).readAsBytesSync(), <int>[1, 2, 3]);
    final Recording sent = host.recordings.recordings.value.singleWhere((Recording r) => r.id == 'rg');
    expect(sent.rawPath, endsWith('rg_raw.flac'));
    expect(host.recordings.wavCopies, isEmpty);
    expect(guest.recordings.wavCopies, isEmpty);
    await host.sync.stopSync();
  });

  test('a device with a version before 1.4 gets WAV and gives WAV', () async {
    final Device host = await Device.create(name: 'host', root: root, songs: <Song>[song('a1', 'A', 'One')]);
    host.recordings.add('rf', 'a1', enhanced: true, flac: true);
    final Device guest = await Device.create(name: 'guest', root: root, songs: <Song>[song('b1', 'B', 'Two')]);
    guest.recordings.add('rg', 'b1', enhanced: true, flac: true);

    // The old host serves its snapshot; the guest of this version must read and write WAV with it.
    final OldHost old = OldHost(host.sync);
    final SyncServerDataSource server = SyncServerDataSource(includeLoopback: true);
    final int port = await server.start(token: 'token', handler: old);
    final String code = SyncOfferModel(
      addresses: await server.localAddresses(),
      port: port,
      token: 'token',
      deviceName: 'old',
    ).encode();
    expect((await guest.sync.syncWith(code)).isSuccess, isTrue);
    await guest.sync.applyChanges(Device.changesOf(guest).map((SyncChange c) => c.id).toSet());
    await until(() => old.sentJson != null);

    // Downloaded by WAV names; the host made WAV copies of its FLAC takes for them.
    final Recording received = guest.recordings.recordings.value.singleWhere((Recording r) => r.id == 'rf');
    expect(received.rawPath, endsWith('rf_raw.wav'));
    expect(File(received.rawPath).readAsBytesSync(), <int>[0x57, 1, 2, 3]);
    expect(File(received.enhancedPath!).readAsBytesSync(), <int>[0x57, 4, 5]);
    expect(host.recordings.wavCopies, hasLength(2));

    // Uploaded as WAV copies under WAV names, and the snapshot names them WAV too.
    expect(old.received, <String>['rg_raw.wav', 'rg_enhanced.wav']);
    expect(guest.recordings.wavCopies, hasLength(2));
    expect(guest.recordings.wavCopies.every((String path) => !File(path).existsSync()), isTrue);
    expect(old.sentJson, contains('recordings/rg_raw.wav'));
    expect(old.sentJson, isNot(contains('.flac')));
    final Recording sent = host.recordings.recordings.value.singleWhere((Recording r) => r.id == 'rg');
    expect(File(sent.rawPath).readAsBytesSync(), <int>[0x57, 1, 2, 3]);
    await server.stop();
  });

  test('a wrong code fails without touching anything', () async {
    final Device guest = await Device.create(name: 'guest', root: root, songs: const <Song>[]);

    expect((await guest.sync.syncWith('not a code')).isFailure, isTrue);
    expect(guest.sync.watchSyncState().value, isA<FailedSyncState>());
  });
}
