import '../../../../core/domain/entities/result.dart';
import '../entities/support_failure.dart';
import '../entities/support_link.dart';

/// Opens the support links outside the app.
abstract interface class SupportRepository {
  /// Opens [link] in the mail app or the browser.
  Future<Result<void, SupportFailure>> openLink(SupportLink link);
}
