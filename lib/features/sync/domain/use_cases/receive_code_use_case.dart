import 'dart:typed_data';

import '../repositories/code_transfer_repository.dart';

/// Takes the content of a QR code the camera saw.
final class ReceiveCodeUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  ReceiveCodeUseCase(this._repository);

  /// Takes the content of a QR code the camera saw.
  Future<void> call(Uint8List bytes) => _repository.receiveCode(bytes);
}
