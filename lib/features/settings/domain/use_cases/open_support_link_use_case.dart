import '../../../../core/domain/entities/result.dart';
import '../entities/support_failure.dart';
import '../entities/support_link.dart';
import '../repositories/support_repository.dart';

/// Use case that opens a support link.
final class OpenSupportLinkUseCase {
  final SupportRepository _repository;

  /// Creates an [OpenSupportLinkUseCase].
  OpenSupportLinkUseCase(this._repository);

  /// Opens [link] in the mail app or the browser.
  Future<Result<void, SupportFailure>> call(SupportLink link) async {
    return _repository.openLink(link);
  }
}
