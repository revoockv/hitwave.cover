import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../../../core/domain/entities/disposable_resource.dart';
import '../../../../core/domain/entities/result.dart';
import '../../domain/entities/code_receive_state.dart';
import '../../domain/entities/shown_code.dart';
import '../../domain/entities/sync_change.dart';
import '../../domain/entities/sync_failure.dart';
import '../../domain/entities/sync_summary.dart';
import '../../domain/repositories/code_transfer_repository.dart';
import '../../domain/repositories/snapshot_repository.dart';
import '../data_sources/code_decoder_data_source.dart';
import '../data_sources/code_encoder_data_source.dart';
import '../models/code_frame_model.dart';

/// [CodeTransferRepository] that sends the snapshot of the library and compares the received one like a backup file.
final class CodeTransferRepositoryImpl implements CodeTransferRepository, DisposableResource {
  /// How long one code stays on the screen: a few frames of a camera.
  static const Duration _codeTime = Duration(milliseconds: 120);
  static const CodeReceiveState _nothingRead = ReadingCodesState(0);
  static const String _sendLog = 'SendCodes: ';
  static const String _receiveLog = 'ReceiveCodes: ';
  static const String _successLog = 'success — ';
  static const String _failureLog = 'failure — ';

  final SnapshotRepository _snapshots;
  final Logger _logger;

  final ValueNotifier<ShownCode?> _shown = ValueNotifier<ShownCode?>(null);
  final ValueNotifier<CodeReceiveState> _receiving = ValueNotifier<CodeReceiveState>(_nothingRead);

  Timer? _timer;
  CodeDecoderDataSource? _decoder;

  /// Creates a [CodeTransferRepositoryImpl].
  CodeTransferRepositoryImpl({required this._snapshots, required this._logger});

  /// Stops the codes and releases the states.
  @override
  void dispose() {
    _timer?.cancel();
    _shown.dispose();
    _receiving.dispose();
  }

  @override
  ValueListenable<ShownCode?> watchShownCode() => _shown;

  @override
  Result<void, SyncFailure> startSending() {
    stopSending();
    try {
      final CodeEncoderDataSource encoder = CodeEncoderDataSource.of(
        _snapshots.takeSnapshot(includeCovers: false).text,
      );
      final Duration roundTime = _codeTime * encoder.partCount;
      int number = 0;
      void show() => _shown.value = ShownCode(bytes: encoder.frame(number++), roundTime: roundTime);
      show();
      _timer = Timer.periodic(_codeTime, (Timer timer) => show());
      _logger.i('$_sendLog$_successLog${encoder.partCount}');
      return Result.ok;
    } on Exception catch (e) {
      _logger.e('$_sendLog$_failureLog$e');
      return const Result.failure(SyncFailure.tooBigForCodes);
    }
  }

  @override
  void stopSending() {
    _timer?.cancel();
    _timer = null;
    _shown.value = null;
  }

  @override
  ValueListenable<CodeReceiveState> watchReceiving() => _receiving;

  @override
  void startReceiving() => stopReceiving();

  @override
  Future<void> receiveCode(Uint8List bytes) async {
    if (_receiving.value is! ReadingCodesState) return;
    final CodeFrameModel? frame = CodeFrameModel.decode(bytes);
    if (frame == null) return;
    CodeDecoderDataSource? decoder = _decoder;
    if (decoder != null && decoder.isComplete) return;
    // The other device started again: its library may have changed.
    if (decoder == null || !decoder.accepts(frame)) {
      decoder = _decoder = CodeDecoderDataSource.startingWith(frame);
    }
    decoder.add(frame);
    _receiving.value = ReadingCodesState(decoder.knownCount / decoder.partCount);
    if (!decoder.isComplete) return;
    try {
      final String text = decoder.text();
      final Result<List<SyncChange>, SyncFailure> opened = await _snapshots.openSnapshot(text: text, filesFolder: null);
      // The user left meanwhile.
      if (_decoder != decoder) return _snapshots.closeSnapshot();
      _receiving.value = opened.when(success: ReviewCodesState.new, failure: FailedCodesState.new);
      _logger.i('$_receiveLog$_successLog${decoder.partCount}');
    } on Exception catch (e) {
      _logger.e('$_receiveLog$_failureLog$e');
      _receiving.value = const FailedCodesState(SyncFailure.interrupted);
    }
  }

  @override
  Future<void> applyReceived(Set<String> chosen) async {
    if (_receiving.value is! ReviewCodesState) return;
    _receiving.value = const ApplyingCodesState();
    final Result<SyncSummary, SyncFailure> applied = await _snapshots.applySnapshot(chosen);
    _receiving.value = applied.when(success: DoneCodesState.new, failure: FailedCodesState.new);
  }

  @override
  void stopReceiving() {
    // Changes that are being made are not stopped halfway.
    if (_receiving.value is ApplyingCodesState) return;
    _decoder = null;
    _snapshots.closeSnapshot();
    _receiving.value = _nothingRead;
  }
}
