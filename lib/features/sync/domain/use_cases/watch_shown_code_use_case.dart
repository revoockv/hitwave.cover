import 'package:flutter/foundation.dart' show ValueListenable;

import '../entities/shown_code.dart';
import '../repositories/code_transfer_repository.dart';

/// Gives the QR code to show now; `null` when nothing is being sent.
final class WatchShownCodeUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  WatchShownCodeUseCase(this._repository);

  /// Gives the QR code to show now; `null` when nothing is being sent.
  ValueListenable<ShownCode?> call() => _repository.watchShownCode();
}
