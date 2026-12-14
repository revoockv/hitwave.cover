import '../repositories/code_transfer_repository.dart';

/// Makes the received changes whose ids are in `chosen`.
final class ApplyReceivedCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  ApplyReceivedCodesUseCase(this._repository);

  /// Makes the received changes whose ids are in `chosen`.
  Future<void> call(Set<String> chosen) => _repository.applyReceived(chosen);
}
