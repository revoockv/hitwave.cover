import 'package:logger/logger.dart';

import '../../../../core/domain/entities/result.dart';
import '../../domain/entities/support_failure.dart';
import '../../domain/entities/support_link.dart';
import '../../domain/repositories/support_repository.dart';
import '../data_sources/external_links_data_source.dart';

/// [SupportRepository] on the mail app and the browser of the system.
final class SupportRepositoryImpl implements SupportRepository {
  static const String _mailPrefix = 'mailto:';
  static const String _mailSubject = '?subject=Hitwave%20Cover';
  static const String _pagePrefix = 'https://';
  static const String _openLog = 'OpenSupportLink: failure — ';

  final ExternalLinksDataSource _links;
  final Logger _logger;

  /// Creates a [SupportRepositoryImpl].
  SupportRepositoryImpl({required this._links, required this._logger});

  @override
  Future<Result<void, SupportFailure>> openLink(SupportLink link) async {
    final (Uri uri, SupportFailure failure) = switch (link) {
      SupportLink.email => (Uri.parse('$_mailPrefix${link.address}$_mailSubject'), SupportFailure.openMail),
      SupportLink.donation => (Uri.parse('$_pagePrefix${link.address}'), SupportFailure.openDonation),
    };
    try {
      return await _links.open(uri) ? Result.ok : Result.failure(failure);
    } on Exception catch (e) {
      _logger.e('$_openLog$e');
      return Result.failure(failure);
    }
  }
}
