import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/data/data_sources/take_audio_codec.dart';
import '../../../../core/domain/entities/disposable_resource.dart';
import '../../../../core/domain/entities/result.dart';
import '../../../song/domain/entities/song_id_change.dart';
import '../../../song/domain/repositories/song_repository.dart';
import '../../../vocal_enhance/domain/entities/enhance_options.dart';
import '../../../vocal_enhance/domain/entities/enhance_report.dart';
import '../../../vocal_enhance/domain/repositories/vocal_enhance_repository.dart';
import '../../domain/entities/imported_recording.dart';
import '../../domain/entities/microphone.dart';
import '../../domain/entities/recorder_state.dart';
import '../../domain/entities/recording.dart';
import '../../domain/entities/recording_status.dart';
import '../../domain/repositories/recordings_repository.dart';
import '../data_sources/hive_recording_service.dart';
import '../data_sources/mp3_encoder_service.dart';
import '../data_sources/take_file_service.dart';
import '../data_sources/recorder_data_source.dart';
import '../models/recording_model.dart';
import '../../../vocal_enhance/domain/entities/vocal_enhance_failure.dart';
import '../../domain/entities/enhance_failure.dart';
import '../../domain/entities/recordings_failure.dart';

/// [RecordingsRepository] on the microphone, the Hive library and the audio engine.
///
/// Enhancements run one after another in the background; a take whose enhancement was cut off
/// by closing the app is marked as failed at the next start, so the user can enhance it again.
///
/// Takes are kept as FLAC. The recorder writes WAV, which becomes FLAC right after recording; the WAV takes of the
/// versions before 1.4 and of older devices become FLAC in the background. Until then a WAV take works as before.
final class RecordingsRepositoryImpl implements RecordingsRepository, DisposableResource {
  static const Duration _tick = Duration(milliseconds: 200);
  static const int _millisecondsPerSecond = 1000;

  /// Highest input level that still counts as no sound at all.
  static const double _silentLevel = 0.01;

  static const String _startLog = 'StartRecording: ';
  static const String _stopLog = 'StopRecording: ';
  static const String _enhanceLog = 'EnhanceRecording: ';
  static const String _mp3Log = 'MakeMp3: ';
  static const String _flacLog = 'TakeToFlac: ';
  static const String _wavLog = 'TakeToWav: ';
  static const String _deleteLog = 'DeleteRecording: ';
  static const String _importLog = 'ImportRecordings: ';
  static const String _songIdLog = 'SongIdChange: ';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';
  static const String _arrowLog = ' → ';
  static const String _dashLog = ' — ';
  static const String _commaLog = ', ';
  static const String _secondsLog = 's';

  static const Uuid _uuid = Uuid();

  final HiveRecordingService _store;
  final RecorderDataSource _recorder;
  final VocalEnhanceRepository _engine;
  final Mp3EncoderService _mp3;
  final TakeFileService _takes;
  final SongRepository _songs;
  final Logger _logger;

  final ValueNotifier<List<Recording>> _recordings = ValueNotifier<List<Recording>>(const <Recording>[]);
  final ValueNotifier<RecorderState> _recorderState = ValueNotifier<RecorderState>(RecorderState.idle);
  final ValueNotifier<String?> _enhancingId = ValueNotifier<String?>(null);
  final Map<String, RecordingModel> _models = <String, RecordingModel>{};

  StreamSubscription<SongIdChange>? _songIdChanges;
  final StreamController<String> _deletions = StreamController<String>.broadcast();
  Timer? _ticker;
  Stopwatch? _stopwatch;
  String? _activeId;
  bool _starting = false;
  DateTime? _activeStartedAt;
  double _peakLevel = 0;

  /// Background jobs, run one at a time: the enhancements first, then the MP3s for sharing.
  final List<_Job> _jobs = <_Job>[];
  bool _working = false;
  Completer<void>? _idle;

  /// Creates a [RecordingsRepositoryImpl].
  RecordingsRepositoryImpl({
    required this._store,
    required this._recorder,
    required this._engine,
    required this._mp3,
    required this._takes,
    required this._songs,
    required this._logger,
  });

  /// Loads the library and follows the song ids; returns this for `registerSingletonAsync`.
  Future<RecordingsRepositoryImpl> init() async {
    for (final RecordingModel model in _store.readAll()) {
      _models[model.id] = model.status == RecordingStatus.enhancing
          ? model.copyWith(status: RecordingStatus.enhanceFailed, enhanceFailure: EnhanceFailure.interrupted.name)
          : model;
    }
    await Future.wait(_models.values.where(_wasInterrupted).map(_store.put));
    _publish();
    _songIdChanges = _songs.watchSongIdChanges().listen(_onSongIdChanged);
    for (final RecordingModel model in _models.values) {
      if (_hasWav(model)) _enqueueFlac(model.id);
    }
    for (final RecordingModel model in _models.values) {
      _enqueueMp3(model.id);
    }
    return this;
  }

  /// Stops the recorder and the subscriptions and releases the state.
  @override
  Future<void> dispose() async {
    _ticker?.cancel();
    _jobs.clear();
    await _songIdChanges?.cancel();
    await _recorder.dispose();
    await _deletions.close();
    _recordings.dispose();
    _recorderState.dispose();
    _enhancingId.dispose();
  }

  @override
  ValueListenable<List<Recording>> watchRecordings() => _recordings;

  @override
  ValueListenable<RecorderState> watchRecorder() => _recorderState;

  @override
  ValueListenable<String?> watchEnhancingRecording() => _enhancingId;

  @override
  Future<Result<List<Microphone>, RecordingsFailure>> listMicrophones() async {
    try {
      return Result.success(await _recorder.microphones());
    } on Exception catch (e) {
      _logger.e('$_startLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.listMicrophones);
    }
  }

  @override
  Future<Result<void, RecordingsFailure>> startRecording(String songId, {String? microphoneId}) async {
    // Starting the microphone takes a while on some phones; a second start meanwhile would run a
    // second recorder over the first one.
    if (_activeId != null || _starting) return const Result.failure(RecordingsFailure.busy);
    _starting = true;
    try {
      if (!await _recorder.hasPermission()) {
        _logger.w('$_startLog$_failureLog${RecordingsFailure.microphonePermission.name}');
        return const Result.failure(RecordingsFailure.microphonePermission);
      }
      final String id = _uuid.v4();
      await _recorder.start(_store.recordingPathOf(id), microphoneId: microphoneId);
      _peakLevel = 0;
      _activeId = id;
      _activeStartedAt = DateTime.now();
      _stopwatch = Stopwatch()..start();
      _recorderState.value = RecordingRecorderState(songId: songId, elapsed: Duration.zero, level: 0);
      _ticker = Timer.periodic(_tick, (_) => unawaited(_onTick(songId)));
      _logger.i('$_startLog$_successLog$songId');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_startLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.start);
    } finally {
      _starting = false;
    }
  }

  @override
  Future<Result<Recording, RecordingsFailure>> stopRecording({required bool trimSilence}) async {
    final String? id = _activeId;
    final RecorderState state = _recorderState.value;
    if (id == null || state is! RecordingRecorderState) return const Result.failure(RecordingsFailure.notRecording);
    _ticker?.cancel();
    _ticker = null;
    final double seconds = (_stopwatch?.elapsedMilliseconds ?? 0) / _millisecondsPerSecond;
    _activeId = null;
    _recorderState.value = RecorderState.idle;
    try {
      final String? path = await _recorder.stop();
      if (path == null) return const Result.failure(RecordingsFailure.save);
      await _store.keepRecorded(id, recorded: path);
      final RecordingModel model = RecordingModel(
        id: id,
        songId: state.songId,
        recordedAt: _activeStartedAt ?? DateTime.now(),
        durationSeconds: seconds,
        rawFile: _store.rawFileOf(id, flac: false),
        enhancedFile: null,
        keptFromSeconds: 0,
        keptToSeconds: null,
        status: RecordingStatus.recorded,
        enhanceFailure: null,
        trimSilence: trimSilence,
        isSilent: _peakLevel <= _silentLevel,
      );
      await _save(model);
      // The take is in the library now; it is enhanced when the user asks for it on its card.
      _enqueue(_flacLog, urgent: true, () => _finishTake(id));
      _enqueueMp3(id);
      _logger.i('$_stopLog$_successLog$id$_commaLog$seconds$_secondsLog');
      return Result.success(_entity(model));
    } on Object catch (e) {
      _logger.e('$_stopLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.save);
    }
  }

  /// The WAV take just recorded becomes FLAC (mono when its two channels are the same, a mono microphone); a failure
  /// here only keeps the WAV.
  Future<void> _finishTake(String id) async {
    final RecordingModel? model = _models[id];
    if (model == null || TakeAudioCodec.isFlacPath(model.rawFile)) return;
    final String wav = _store.pathOf(model.rawFile);
    try {
      await _takes.finishTake(recordedPath: wav, flacPath: _store.rawPathOf(id));
    } on Object catch (e) {
      _logger.w('$_flacLog$_failureLog$e');
      return;
    }
    await _keepFlac(id, enhanced: false, wavFile: model.rawFile);
  }

  /// Makes FLAC of the WAV files of [id] (a take of a version before 1.4 or of an older device); a file that cannot
  /// become FLAC exactly stays WAV.
  Future<void> _convertToFlac(String id) async {
    for (final bool enhanced in <bool>[false, true]) {
      final RecordingModel? model = _models[id];
      final String? file = enhanced ? model?.enhancedFile : model?.rawFile;
      if (file == null || TakeAudioCodec.isFlacPath(file)) continue;
      final String wav = _store.pathOf(file);
      if (!await _store.hasFile(wav)) continue;
      try {
        await _takes.toFlac(wavPath: wav, flacPath: enhanced ? _store.enhancedPathOf(id) : _store.rawPathOf(id));
      } on Object catch (e) {
        _logger.w('$_flacLog$_failureLog$id$_dashLog$e');
        continue;
      }
      await _keepFlac(id, enhanced: enhanced, wavFile: file);
    }
  }

  /// Points the recording [id] to its new FLAC file instead of [wavFile] and deletes the WAV.
  Future<void> _keepFlac(String id, {required bool enhanced, required String wavFile}) async {
    final String flac = enhanced ? _store.enhancedFileOf(id) : _store.rawFileOf(id);
    final RecordingModel? current = _models[id];
    if (current == null) {
      // Deleted meanwhile.
      await _store.deleteFile(_store.pathOf(flac));
      return;
    }
    await _save(enhanced ? current.copyWith(enhancedFile: flac) : current.copyWith(rawFile: flac));
    await _deleteQuietly(_store.pathOf(wavFile));
    _logger.i('$_flacLog$_successLog$flac');
  }

  /// Deletes [path]; a file the system keeps (one being played) is only logged.
  Future<void> _deleteQuietly(String path) async {
    try {
      await _store.deleteFile(path);
    } on Object catch (e) {
      _logger.w('$_flacLog$_failureLog$e');
    }
  }

  void _enqueueFlac(String id) => _enqueue(_flacLog, () => _convertToFlac(id));

  static bool _hasWav(RecordingModel model) {
    final String? enhanced = model.enhancedFile;
    return !TakeAudioCodec.isFlacPath(model.rawFile) || (enhanced != null && !TakeAudioCodec.isFlacPath(enhanced));
  }

  @override
  Future<Result<void, RecordingsFailure>> enhanceAgain({required String recordingId, required bool trimSilence}) async {
    final RecordingModel? model = _models[recordingId];
    if (model == null) return const Result.failure(RecordingsFailure.notFound);
    await _save(model.copyWith(status: RecordingStatus.enhancing, clearEnhanceFailure: true, trimSilence: trimSilence));
    _enqueueEnhancement(recordingId);
    return Result.ok;
  }

  @override
  Stream<String> watchRecordingDeletions() => _deletions.stream;

  @override
  Future<Result<void, RecordingsFailure>> deleteRecording(String recordingId) async {
    try {
      await _store.delete(recordingId);
      _models.remove(recordingId);
      _publish();
      _deletions.add(recordingId);
      _logger.i('$_deleteLog$_successLog$recordingId');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_deleteLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.delete);
    }
  }

  @override
  Future<Result<void, RecordingsFailure>> deleteAllRecordings() async {
    for (final String id in List<String>.of(_models.keys)) {
      final Result<void, RecordingsFailure> deleted = await deleteRecording(id);
      if (deleted.isFailure) return deleted;
    }
    return Result.ok;
  }

  @override
  Future<Result<void, RecordingsFailure>> importRecordings(List<ImportedRecording> recordings) async {
    try {
      for (final ImportedRecording imported in recordings) {
        if (_models.containsKey(imported.id)) continue;
        final String id = imported.id ?? _uuid.v4();
        // A take keeps its format (WAV from an older version) and becomes FLAC in the background.
        final String rawFile = _store.rawFileOf(id, flac: TakeAudioCodec.isFlacPath(imported.rawFilePath));
        await _store.moveFile(from: imported.rawFilePath, to: _store.pathOf(rawFile));
        final String? enhancedPath = imported.enhancedFilePath;
        final String? enhancedFile = enhancedPath == null
            ? null
            : _store.enhancedFileOf(id, flac: TakeAudioCodec.isFlacPath(enhancedPath));
        if (enhancedPath != null && enhancedFile != null) {
          await _store.moveFile(from: enhancedPath, to: _store.pathOf(enhancedFile));
        }
        final RecordingModel model = RecordingModel(
          id: id,
          songId: imported.songId,
          recordedAt: imported.recordedAt,
          durationSeconds: imported.durationSeconds,
          rawFile: rawFile,
          enhancedFile: enhancedFile,
          keptFromSeconds: imported.keptFromSeconds,
          keptToSeconds: imported.keptToSeconds,
          status: enhancedFile == null ? RecordingStatus.recorded : RecordingStatus.enhanced,
          enhanceFailure: null,
          trimSilence: false,
        );
        await _save(model);
        if (_hasWav(model)) _enqueueFlac(id);
        _enqueueMp3(id);
      }
      _logger.i('$_importLog$_successLog${recordings.length}');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_importLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.importRecordings);
    }
  }

  @override
  Future<Result<void, RecordingsFailure>> writeWav({required String takePath, required String wavPath}) async {
    try {
      await _takes.toWav(flacPath: takePath, wavPath: wavPath);
      return Result.ok;
    } on Object catch (e) {
      _logger.e('$_wavLog$_failureLog$e');
      return const Result.failure(RecordingsFailure.writeWav);
    }
  }

  Future<void> _onTick(String songId) async {
    if (_activeId == null) return;
    double level = 0;
    try {
      level = await _recorder.level();
    } on Exception {
      level = 0;
    }
    if (_activeId == null) return;
    if (level > _peakLevel) _peakLevel = level;
    _recorderState.value = RecordingRecorderState(
      songId: songId,
      elapsed: _stopwatch?.elapsed ?? Duration.zero,
      level: level,
    );
  }

  /// Completes when every background job is done (for tests).
  @visibleForTesting
  Future<void> get whenIdle => !_working && _jobs.isEmpty ? Future<void>.value() : (_idle ??= Completer<void>()).future;

  void _enqueueEnhancement(String id) => _enqueue(_enhanceLog, urgent: true, () => _enhance(id));

  /// Queues [job]. An [urgent] job (an enhancement) goes before every job that is not (the MP3s,
  /// which only sharing needs and which sharing can also make itself), so a new take is enhanced
  /// at once even when the MP3s of many older takes are waiting. A failing job is logged and never
  /// stops the queue.
  void _enqueue(String label, Future<void> Function() job, {bool urgent = false}) {
    final _Job entry = _Job(label, job, urgent: urgent);
    if (urgent) {
      final int firstLater = _jobs.indexWhere((_Job queued) => !queued.urgent);
      _jobs.insert(firstLater < 0 ? _jobs.length : firstLater, entry);
    } else {
      _jobs.add(entry);
    }
    unawaited(_work());
  }

  Future<void> _work() async {
    if (_working) return;
    _working = true;
    while (_jobs.isNotEmpty) {
      final _Job job = _jobs.removeAt(0);
      try {
        await job.run();
      } on Object catch (e, stack) {
        _logger.e('${job.label}$_failureLog$e', stackTrace: stack);
      }
    }
    _working = false;
    _idle?.complete();
    _idle = null;
  }

  /// Makes the MP3s of [id] for sharing, after the enhancements waiting before it.
  void _enqueueMp3(String id, {bool replaceEnhanced = false}) {
    _enqueue(_mp3Log, () => _makeMp3s(id, replaceEnhanced: replaceEnhanced));
  }

  /// Makes the MP3 of the enhanced take (again, when [replaceEnhanced]) and of the raw one, unless
  /// they exist. A failure is only logged: sharing makes a missing MP3 itself.
  Future<void> _makeMp3s(String id, {required bool replaceEnhanced}) async {
    final RecordingModel? model = _models[id];
    if (model == null) return;
    final String? enhanced = model.status == RecordingStatus.enhanced && model.enhancedFile != null
        ? _store.pathOf(model.enhancedFile!)
        : null;
    final List<String> takes = <String>[?enhanced, _store.pathOf(model.rawFile)];
    for (final String take in takes) {
      final String mp3 = Mp3EncoderService.mp3PathOf(take);
      try {
        final bool replace = replaceEnhanced && take == enhanced;
        if ((!replace && await _store.hasFile(mp3)) || !await _store.hasFile(take)) continue;
        await _mp3.encode(takePath: take, mp3Path: mp3);
        _logger.i('$_mp3Log$_successLog$mp3');
      } on Object catch (e) {
        _logger.w('$_mp3Log$_failureLog$e');
      }
    }
  }

  /// Enhances [id]; anything going wrong marks the take as not enhanced (it can be retried).
  Future<void> _enhance(String id) async {
    try {
      await _enhanceOrThrow(id);
    } on Object catch (e) {
      _logger.e('$_enhanceLog$_failureLog$id$_dashLog$e');
      final RecordingModel? current = _models[id];
      if (current == null || current.status != RecordingStatus.enhancing) return;
      await _save(current.copyWith(status: RecordingStatus.enhanceFailed, enhanceFailure: EnhanceFailure.failed.name));
    }
  }

  Future<void> _enhanceOrThrow(String id) async {
    final RecordingModel? model = _models[id];
    if (model == null) return;
    await _store.deleteFile(Mp3EncoderService.mp3PathOf(_store.enhancedPathOf(id)));
    final Result<EnhanceReport, VocalEnhanceFailure> result;
    final EnhanceOptions options = _engine.watchOptions().value;
    _enhancingId.value = id;
    try {
      result = await _engine.enhanceRecording(
        inputPath: _store.pathOf(model.rawFile),
        outputPath: _store.enhancedPathOf(id),
        preset: options.preset,
        roomToneSeconds: null,
        trimSilence: model.trimSilence,
        settings: options.changes,
      );
    } finally {
      _enhancingId.value = null;
    }
    final RecordingModel? current = _models[id];
    if (current == null) return; // deleted meanwhile
    final RecordingModel updated = switch (result) {
      SuccessResult<EnhanceReport, VocalEnhanceFailure>(:final EnhanceReport value) => current.copyWith(
        durationSeconds: value.before.durationSeconds,
        enhancedFile: _store.enhancedFileOf(id),
        keptFromSeconds: value.keptFromSeconds,
        keptToSeconds: value.keptToSeconds,
        status: RecordingStatus.enhanced,
        clearEnhanceFailure: true,
      ),
      FailureResult<EnhanceReport, VocalEnhanceFailure>(:final VocalEnhanceFailure failure) => current.copyWith(
        status: RecordingStatus.enhanceFailed,
        enhanceFailure:
            (failure == VocalEnhanceFailure.unavailable ? EnhanceFailure.unavailable : EnhanceFailure.failed).name,
      ),
    };
    try {
      await _save(updated);
      final String? previous = current.enhancedFile;
      if (updated.status == RecordingStatus.enhanced && previous != null && previous != updated.enhancedFile) {
        // The enhanced WAV of an older version, replaced by the FLAC.
        await _deleteQuietly(_store.pathOf(previous));
      }
      _logger.i('$_enhanceLog${updated.status.name}$_dashLog$id');
      if (updated.status == RecordingStatus.enhanced) _enqueueMp3(id, replaceEnhanced: true);
    } on Exception catch (e) {
      _logger.e('$_enhanceLog$_failureLog$e');
    }
  }

  Future<void> _onSongIdChanged(SongIdChange change) async {
    try {
      switch (change) {
        case SongMovedIdChange(:final String fromId, :final String toId):
          for (final RecordingModel model in _models.values.where((RecordingModel m) => m.songId == fromId).toList()) {
            await _save(model.copyWith(songId: toId));
          }
          _logger.i('$_songIdLog$fromId$_arrowLog$toId');
        case SongDeletedIdChange(:final String songId):
          for (final RecordingModel model in _models.values.where((RecordingModel m) => m.songId == songId).toList()) {
            await _store.delete(model.id);
            _models.remove(model.id);
          }
          _publish();
          _logger.i('$_songIdLog$_deleteLog$songId');
      }
    } on Exception catch (e) {
      _logger.e('$_songIdLog$_failureLog$e');
    }
  }

  Future<void> _save(RecordingModel model) async {
    await _store.put(model);
    _models[model.id] = model;
    _publish();
  }

  void _publish() {
    final List<Recording> recordings = _models.values.map(_entity).toList()
      ..sort((Recording a, Recording b) => b.recordedAt.compareTo(a.recordedAt));
    _recordings.value = recordings;
  }

  Recording _entity(RecordingModel model) => model.toEntity(folder: _store.folder);

  bool _wasInterrupted(RecordingModel model) => model.enhanceFailure == EnhanceFailure.interrupted.name;
}

/// A background job of the recordings.
final class _Job {
  final String label;
  final Future<void> Function() run;
  final bool urgent;

  _Job(this.label, this.run, {required this.urgent});
}
