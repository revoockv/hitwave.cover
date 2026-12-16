import '../repositories/code_transfer_repository.dart';

/// Forgets what was received.
final class StopReceivingCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  StopReceivingCodesUseCase(this._repository);

  /// Forgets what was received.
  void call() => _repository.stopReceiving();
}
