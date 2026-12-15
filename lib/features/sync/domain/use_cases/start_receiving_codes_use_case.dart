import '../repositories/code_transfer_repository.dart';

/// Gets ready to read a new transfer.
final class StartReceivingCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  StartReceivingCodesUseCase(this._repository);

  /// Gets ready to read a new transfer.
  void call() => _repository.startReceiving();
}
