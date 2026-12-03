import 'package:url_launcher/url_launcher.dart';

/// Opens links in other apps.
abstract interface class ExternalLinksDataSource {
  /// Opens [uri] in the app the system has for it; `false` when the system refused.
  Future<bool> open(Uri uri);
}

/// [ExternalLinksDataSource] on url_launcher.
final class UrlLauncherLinksDataSource implements ExternalLinksDataSource {
  @override
  Future<bool> open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
