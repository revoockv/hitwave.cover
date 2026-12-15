import 'package:flutter/foundation.dart' show ValueListenable;

import '../entities/code_receive_state.dart';
import '../repositories/code_transfer_repository.dart';

/// Gives the state of the transfer read from QR codes.
final class WatchReceivedCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  WatchReceivedCodesUseCase(this._repository);

  /// Gives the state of the transfer read from QR codes.
  ValueListenable<CodeReceiveState> call() => _repository.watchReceiving();
}
