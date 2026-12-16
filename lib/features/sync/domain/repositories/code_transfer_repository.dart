import 'dart:typed_data';

import 'package:flutter/foundation.dart' show ValueListenable;

import '../../../../core/domain/entities/result.dart';
import '../entities/code_receive_state.dart';
import '../entities/shown_code.dart';
import '../entities/sync_failure.dart';

/// Carries the library, without the files of the covers, from one device to another through changing QR codes: one shows
/// them, the other reads them with its camera. It needs no network, so it works with the web version too.
abstract interface class CodeTransferRepository {
  /// The code to show now; `null` when nothing is being sent.
  ValueListenable<ShownCode?> watchShownCode();

  /// Starts showing codes with the library as it is now.
  Result<void, SyncFailure> startSending();

  /// Stops showing codes.
  void stopSending();

  /// The state of the receiving.
  ValueListenable<CodeReceiveState> watchReceiving();

  /// Gets ready to read a new transfer.
  void startReceiving();

  /// Takes the content of a QR code the camera saw; codes of something else are ignored.
  Future<void> receiveCode(Uint8List bytes);

  /// Makes the received changes whose ids are in [chosen].
  Future<void> applyReceived(Set<String> chosen);

  /// Forgets what was received.
  void stopReceiving();
}
