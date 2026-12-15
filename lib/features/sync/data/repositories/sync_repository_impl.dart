import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/disposable_resource.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../../core/data/data_sources/take_audio_codec.dart';
import '../../../recordings/domain/entities/recording.dart';
import '../../../recordings/domain/entities/recordings_failure.dart';
import '../../../recordings/domain/repositories/recordings_repository.dart';
import '../../../song/domain/entities/song.dart';
import '../../../song/domain/entities/song_id_change.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../domain/entities/sync_change.dart';
import '../../domain/entities/sync_state.dart';
import '../../domain/entities/sync_summary.dart';
import '../../domain/repositories/sync_repository.dart';
import '../data_sources/hive_sync_tombstone_service.dart';
import '../data_sources/sync_client_data_source.dart';
import '../data_sources/sync_server_data_source.dart';
import '../models/library_change.dart';
import '../models/library_decisions.dart';
import '../models/library_plan_result.dart';
import '../models/sync_counts_model.dart';
import '../models/sync_envelope_model.dart';
import '../models/sync_offer_model.dart';
import '../models/sync_snapshot_model.dart';
import '../models/sync_song_key_model.dart';
import '../../domain/entities/sync_failure.dart';
import '../../domain/entities/sync_step.dart';
import '../models/sync_step_model.dart';
import 'library_merger.dart';
import 'snapshot_comparison.dart';

/// [SyncRepository] over HTTP on the local network.
///
/// The device that scans the code drives the exchange: it takes the snapshot of the host and
/// lists every change, both ways: what each device misses, what was deleted on one side and is
/// still on the other, songs that differ. When there are any, it waits for the user to choose
/// which to make. Then it makes its own side of them, downloads the chosen covers it misses and
/// merges, uploads the chosen covers the host misses and sends its snapshot (without what was not
/// chosen) with a plan of what the host must delete, update and bring back; the host applies the
/// plan and merges. Songs are matched by artist and name, covers and practice sessions by ids.
/// Deletions made on this device are remembered (tombstones) from [init] on.
final class SyncRepositoryImpl implements SyncRepository, SyncHostHandler, DisposableResource {
  static const String _quoteOpen = '«';
  static const String _quoteClose = '»';
  static const int _downloadAttempts = 2;
  static const String _stepSeparator = ' ';
  static const String _portSeparator = ':';
  static const String _countSeparator = '/';
  static const String _tempPrefix = 'hitwave_sync_';
  static const String _separator = '/';
  static const String _hostLog = 'SyncHost: ';
  static const String _clientLog = 'SyncWith: ';
  static const String _tombstoneLog = 'SyncTombstone: ';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';
  static const String _changesLog = ' changes';
  static const Duration _closeDelay = Duration(seconds: 1);

  static const Uuid _uuid = Uuid();

  final SongRepository _songs;
  final RecordingsRepository _recordings;
  final LibraryMerger _merger;
  final HiveSyncTombstoneService _tombstones;
  final SyncServerDataSource _server;
  final SyncClientDataSource _client;
  final Logger _logger;
  final String _deviceName;

  final ValueNotifier<SyncState> _state = ValueNotifier<SyncState>(SyncState.idle);

  StreamSubscription<SongIdChange>? _songIdChanges;
  StreamSubscription<String>? _coverDeletions;

  /// Folder of the files the other device uploaded to this host, and of the WAV copies made for it.
  Directory? _received;

  /// The exchange that waits for the user's choices.
  _PendingSync? _pending;

  /// Name of the device that connected to this host.
  String? _peerName;

  /// Creates a [SyncRepositoryImpl]; [deviceName] is shown on the other device.
  SyncRepositoryImpl({
    required this._songs,
    required this._recordings,
    required this._merger,
    required this._tombstones,
    required this._server,
    required this._client,
    required this._logger,
    required this._deviceName,
  });

  /// Starts remembering the deletions of songs and covers; returns this for the DI.
  SyncRepositoryImpl init() {
    _songIdChanges = _songs.watchSongIdChanges().listen(_onSongIdChanged);
    _coverDeletions = _recordings.watchRecordingDeletions().listen(_onCoverDeleted);
    return this;
  }

  /// Stops the server and the subscriptions and releases the state.
  @override
  Future<void> dispose() async {
    await _songIdChanges?.cancel();
    await _coverDeletions?.cancel();
    await _server.stop();
    await _deleteReceived();
    _state.dispose();
  }

  @override
  ValueListenable<SyncState> watchSyncState() => _state;

  @override
  bool isSupported() => !kIsWeb;

  @override
  Future<Result<void, SyncFailure>> startHosting() async {
    if (_isBusy) return const Result.failure(SyncFailure.busy);
    try {
      final List<String> addresses = await _server.localAddresses();
      if (addresses.isEmpty) return _fail(SyncFailure.noNetwork);
      final String token = _uuid.v4();
      final int port = await _server.start(token: token, handler: this);
      final String code = SyncOfferModel(
        addresses: addresses,
        port: port,
        token: token,
        deviceName: _deviceName,
      ).encode();
      _state.value = HostingSyncState(code);
      _logger.i('$_hostLog$_successLog${addresses.join(_stepSeparator)}$_portSeparator$port');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_hostLog$_failureLog$e');
      return _fail(SyncFailure.host);
    }
  }

  @override
  Future<Result<void, SyncFailure>> stopSync() async {
    final _PendingSync? pending = _pending;
    _pending = null;
    if (pending != null) await _client.abort(pending.base, pending.offer.token, SyncFailure.cancelled.name);
    await _server.stop();
    await _deleteReceived();
    _state.value = SyncState.idle;
    return Result.ok;
  }

  @override
  Future<Result<void, SyncFailure>> syncWith(String code) async {
    if (_isBusy) return const Result.failure(SyncFailure.busy);
    final SyncOfferModel offer;
    try {
      offer = SyncOfferModel.decode(code);
    } on FormatException catch (e) {
      _logger.w('$_clientLog$_failureLog$e');
      return _fail(SyncFailure.notACode);
    }
    await _server.stop();
    Uri? connected;
    try {
      _step(const SyncStepModel(SyncStep.connecting), null);
      final Uri base = await _client.connect(addresses: offer.addresses, port: offer.port, token: offer.token);
      connected = base;
      _report(base, offer.token, const SyncStepModel(SyncStep.reading), null);
      final SyncSnapshotModel remote = SyncSnapshotModel.fromJsonText(await _client.snapshot(base, offer.token));
      final _PendingSync pending = _PendingSync(
        base: base,
        offer: offer,
        remote: remote,
        changes: SnapshotComparison.changesBetween(_merger.snapshot(), remote),
      );
      if (pending.changes.isEmpty) return await _finish(pending, const <String>{});
      _pending = pending;
      _state.value = ReviewSyncState(
        changes: <SyncChange>[for (final LibraryChange c in pending.changes) c.change],
        peerName: offer.deviceName,
      );
      unawaited(_client.progress(base, offer.token, const SyncStepModel(SyncStep.choosing).encode()));
      _logger.i('$_clientLog${pending.changes.length}$_changesLog');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_clientLog$_failureLog$e');
      final SyncFailure failure = e is SocketException ? SyncFailure.connect : SyncFailure.interrupted;
      if (connected != null) await _client.abort(connected, offer.token, failure.name);
      return _fail(failure);
    }
  }

  @override
  Future<Result<void, SyncFailure>> applyChanges(Set<String> chosen) async {
    final _PendingSync? pending = _pending;
    _pending = null;
    if (pending == null) return const Result.failure(SyncFailure.nothingWaits);
    return _finish(pending, chosen);
  }

  @override
  void onConnected(String deviceName) {
    _peerName = deviceName.isEmpty ? null : '$_quoteOpen$deviceName$_quoteClose';
    _state.value = SyncingSyncState(step: SyncStep.joined, fraction: null, isPeer: true, peerName: _peerName);
  }

  @override
  void onPeerProgress(String step) {
    if (_state.value is DoneSyncState) return;
    final SyncStepModel? model = SyncStepModel.decode(step);
    if (model == null) return;
    _state.value = SyncingSyncState(
      step: model.step,
      done: model.done,
      total: model.total,
      fraction: null,
      isPeer: true,
      peerName: _peerName,
    );
  }

  @override
  void onPeerFailed(String message) {
    _state.value = FailedSyncState(
      SyncFailure.peerStopped,
      peerName: _peerName,
      peerFailure: SyncFailure.values.asNameMap()[message] ?? SyncFailure.interrupted,
    );
    unawaited(_deleteReceived());
    unawaited(Future<void>.delayed(_closeDelay, _server.stop));
  }

  @override
  Future<String> snapshot() async => _merger.snapshot().toJsonText();

  /// The take called [name]; a device with a version before 1.4 asks for WAV, so a FLAC take is written as WAV for it.
  @override
  Future<String?> filePath(String name) async {
    for (final Recording recording in _recordings.watchRecordings().value) {
      final SyncRecordingModel model = SyncRecordingModel.fromEntity(recording);
      for (final bool enhanced in <bool>[false, true]) {
        final String? path = enhanced ? recording.enhancedPath : recording.rawPath;
        if (path == null) continue;
        if (name == (enhanced ? model.enhancedFile : model.rawFile)) return path;
        if (name == SyncRecordingModel.fileName(recording.id, enhanced: enhanced, flac: false)) {
          return _wavCopy(path, name, await _receivedFolder());
        }
      }
    }
    return null;
  }

  @override
  Future<void> receiveFile(String name, Stream<List<int>> data) async {
    final Directory folder = await _receivedFolder();
    final IOSink sink = _fileIn(folder, name).openWrite();
    try {
      await sink.addStream(data);
    } finally {
      await sink.close();
    }
  }

  @override
  Future<String> receiveSnapshot({required String json, required String receivedJson}) async {
    try {
      final SyncEnvelopeModel envelope = SyncEnvelopeModel.fromJsonText(json);
      final LibraryPlanResult applied = await _merger.applyPlan(envelope.plan);
      final SyncCountsModel merged = await _merger.merge(envelope.snapshot, _received?.path);
      final SyncCountsModel received = merged.plus(deleted: applied.deleted, updated: applied.updated);
      final SyncCountsModel sent = SyncCountsModel.fromJsonText(receivedJson);
      _state.value = DoneSyncState(_summary(here: received, there: sent));
      _logger.i(
        '$_hostLog$_successLog${received.songs}$_countSeparator${received.covers}$_countSeparator'
        '${received.sessions}$_countSeparator${received.deleted}$_countSeparator${received.updated}',
      );
      return received.toJsonText();
    } on Exception catch (e) {
      _logger.e('$_hostLog$_failureLog$e');
      _state.value = const FailedSyncState(SyncFailure.interrupted);
      rethrow;
    } finally {
      await _deleteReceived();
      unawaited(Future<void>.delayed(_closeDelay, _server.stop));
    }
  }

  bool get _isBusy => _state.value is SyncingSyncState || _pending != null;

  /// Makes the [chosen] changes on this device, exchanges the covers and sends the snapshot and
  /// the plan for the other device.
  Future<Result<void, SyncFailure>> _finish(_PendingSync pending, Set<String> chosen) async {
    Directory? folder;
    try {
      final String token = pending.offer.token;
      final Uri base = pending.base;
      _report(base, token, const SyncStepModel(SyncStep.applying), null);
      final LibraryDecisions decisions = await _merger.decide(pending.changes, chosen);
      final SyncSnapshotModel remote = pending.remote;

      final Set<String> localIds = _recordings.watchRecordings().value.map(_recordingId).toSet();
      final Map<String, String> remoteSongKeys = <String, String>{
        for (final Song song in remote.songs) song.id: _keyOf(song),
      };
      final List<SyncRecordingModel> missing = remote.recordings
          .where(
            (SyncRecordingModel recording) =>
                !localIds.contains(recording.id) &&
                !decisions.skipCovers.contains(recording.id) &&
                !decisions.skipSongs.contains(remoteSongKeys[recording.songId]),
          )
          .toList();
      folder = await Directory.systemTemp.createTemp(_tempPrefix);
      for (int index = 0; index < missing.length; index++) {
        _report(
          base,
          token,
          SyncStepModel(SyncStep.downloading, done: index + 1, total: missing.length),
          index / missing.length,
        );
        final SyncRecordingModel recording = missing[index];
        await _download(base, token, recording.rawFile, folder);
        if (recording.hasEnhanced) await _download(base, token, recording.enhancedFile, folder);
      }

      _report(base, token, const SyncStepModel(SyncStep.merging), null);
      final SyncCountsModel received = (await _merger.merge(
        remote,
        folder.path,
        skipSongs: decisions.skipSongs,
        skipCovers: decisions.skipCovers,
        skipSessions: decisions.skipSessions,
        skipOpened: decisions.skipOpened,
        skipPlayed: decisions.skipPlayed,
      )).plus(deleted: decisions.deletedHere, updated: decisions.updatedHere);

      final SyncSnapshotModel local = LibraryMerger.withoutSkipped(_merger.snapshot(), decisions);
      final Set<String> remoteIds = remote.recordings.map(_syncRecordingId).toSet();
      final List<Recording> toSend = _recordings
          .watchRecordings()
          .value
          .where(
            (Recording recording) =>
                !remoteIds.contains(recording.id) &&
                local.recordings.any((SyncRecordingModel r) => r.id == recording.id),
          )
          .toList();
      for (int index = 0; index < toSend.length; index++) {
        _report(
          base,
          token,
          SyncStepModel(SyncStep.uploading, done: index + 1, total: toSend.length),
          index / toSend.length,
        );
        // A host with a version before 1.4 reads only WAV.
        final SyncRecordingModel found = SyncRecordingModel.fromEntity(toSend[index]);
        final SyncRecordingModel model = remote.readsFlac ? found : found.asWav();
        await _upload(base, token, model.rawFile, toSend[index].rawPath, folder);
        final String? enhanced = toSend[index].enhancedPath;
        if (model.hasEnhanced && enhanced != null) {
          await _upload(base, token, model.enhancedFile, enhanced, folder);
        }
      }

      _report(base, token, const SyncStepModel(SyncStep.merging), null);
      final SyncCountsModel sent = SyncCountsModel.fromJsonText(
        await _client.sendSnapshot(
          base: base,
          token: token,
          json: SyncEnvelopeModel(
            snapshot: remote.readsFlac ? local : local.withRecordings(local.recordings.map(_asWav).toList()),
            plan: decisions.plan,
          ).toJsonText(),
          receivedJson: received.toJsonText(),
        ),
      );
      _state.value = DoneSyncState(_summary(here: received, there: sent));
      _logger.i('$_clientLog$_successLog${pending.offer.deviceName}');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_clientLog$_failureLog$e');
      final SyncFailure failure = e is SocketException ? SyncFailure.connect : SyncFailure.interrupted;
      await _client.abort(pending.base, pending.offer.token, failure.name);
      return _fail(failure);
    } finally {
      if (folder != null) await _deleteFolder(folder);
    }
  }

  Future<void> _onSongIdChanged(SongIdChange change) async {
    if (change case SongDeletedIdChange(:final String? author, :final String? name)) {
      if (author == null || name == null) return;
      try {
        await _tombstones.putSong(SyncSongKeyModel(author: author, name: name));
      } on Exception catch (e) {
        _logger.e('$_tombstoneLog$_failureLog$e');
      }
    }
  }

  Future<void> _onCoverDeleted(String id) async {
    try {
      await _tombstones.putCover(id);
    } on Exception catch (e) {
      _logger.e('$_tombstoneLog$_failureLog$e');
    }
  }

  /// Shows [step] here and tells the hosting device.
  void _report(Uri base, String token, SyncStepModel step, double? fraction) {
    _step(step, fraction);
    unawaited(_client.progress(base, token, step.encode()));
  }

  /// Uploads the take at [path] as [name]; a WAV name for a FLAC take sends a WAV copy made in [folder].
  Future<void> _upload(Uri base, String token, String name, String path, Directory folder) async {
    final bool asWav = !TakeAudioCodec.isFlacPath(name) && TakeAudioCodec.isFlacPath(path);
    final String file = asWav ? await _wavCopy(path, name, folder) : path;
    try {
      await _client.upload(base: base, token: token, name: name, from: File(file));
    } finally {
      if (asWav) await _deleteFile(file);
    }
  }

  /// A WAV copy called [name] in [folder] of the take at [path].
  Future<String> _wavCopy(String path, String name, Directory folder) async {
    final String wav = _fileIn(folder, name).path;
    switch (await _recordings.writeWav(takePath: path, wavPath: wav)) {
      case SuccessResult<void, RecordingsFailure>():
        return wav;
      case FailureResult<void, RecordingsFailure>(:final RecordingsFailure failure):
        throw FileSystemException(failure.name, path);
    }
  }

  Future<Directory> _receivedFolder() async => _received ??= await Directory.systemTemp.createTemp(_tempPrefix);

  static Future<void> _deleteFile(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // A temporary file the system cleans up anyway.
    }
  }

  /// Downloads [name] into [folder], once more when the first transfer is cut.
  Future<void> _download(Uri base, String token, String name, Directory folder) async {
    for (int attempt = 1; ; attempt++) {
      try {
        await _client.download(base: base, token: token, name: name, to: _fileIn(folder, name));
        return;
      } on Exception {
        if (attempt >= _downloadAttempts) rethrow;
      }
    }
  }

  void _step(SyncStepModel step, double? fraction) {
    _state.value = SyncingSyncState(step: step.step, done: step.done, total: step.total, fraction: fraction);
  }

  Result<void, SyncFailure> _fail(SyncFailure failure) {
    _state.value = FailedSyncState(failure);
    return Result.failure(failure);
  }

  Future<void> _deleteReceived() async {
    final Directory? folder = _received;
    _received = null;
    if (folder != null) await _deleteFolder(folder);
  }

  static Future<void> _deleteFolder(Directory folder) async {
    try {
      if (await folder.exists()) await folder.delete(recursive: true);
    } on FileSystemException {
      // A temporary folder the system cleans up anyway.
    }
  }

  static SyncSummary _summary({required SyncCountsModel here, required SyncCountsModel there}) => SyncSummary(
    songsReceived: here.songs,
    coversReceived: here.covers,
    sessionsReceived: here.sessions,
    songsSent: there.songs,
    coversSent: there.covers,
    sessionsSent: there.sessions,
    deletedHere: here.deleted,
    deletedThere: there.deleted,
    updatedHere: here.updated,
    updatedThere: there.updated,
  );

  static File _fileIn(Directory folder, String name) => File('${folder.path}$_separator$name');

  static String _keyOf(Song song) => SyncSongKeyModel.keyOf(author: song.author, name: song.name);

  static String _recordingId(Recording recording) => recording.id;

  static String _syncRecordingId(SyncRecordingModel recording) => recording.id;

  static SyncRecordingModel _asWav(SyncRecordingModel recording) => recording.asWav();
}

/// An exchange that waits for the user's choices.
final class _PendingSync {
  final Uri base;
  final SyncOfferModel offer;
  final SyncSnapshotModel remote;
  final List<LibraryChange> changes;

  const _PendingSync({required this.base, required this.offer, required this.remote, required this.changes});
}
