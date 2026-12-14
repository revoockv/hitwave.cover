import '../repositories/code_transfer_repository.dart';

/// Stops showing QR codes.
final class StopSendingCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  StopSendingCodesUseCase(this._repository);

  /// Stops showing QR codes.
  void call() => _repository.stopSending();
}
