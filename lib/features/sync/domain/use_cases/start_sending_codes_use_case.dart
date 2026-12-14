import '../../../../core/domain/entities/result.dart';
import '../entities/sync_failure.dart';
import '../repositories/code_transfer_repository.dart';

/// Starts showing the library as changing QR codes.
final class StartSendingCodesUseCase {
  final CodeTransferRepository _repository;

  /// Creates the use case.
  StartSendingCodesUseCase(this._repository);

  /// Starts showing the library as changing QR codes.
  Result<void, SyncFailure> call() => _repository.startSending();
}
