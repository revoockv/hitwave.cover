import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/features/settings/data/data_sources/external_links_data_source.dart';
import 'package:hitwave.cover/features/settings/data/repositories/support_repository_impl.dart';
import 'package:hitwave.cover/features/settings/domain/entities/support_failure.dart';
import 'package:hitwave.cover/features/settings/domain/entities/support_link.dart';
import 'package:logger/logger.dart';

final class _FakeLinks implements ExternalLinksDataSource {
  final List<String> opened = <String>[];
  bool isAccepted = true;
  Exception? error;

  @override
  Future<bool> open(Uri uri) async {
    if (error case final Exception error) throw error;
    opened.add(uri.toString());
    return isAccepted;
  }
}

void main() {
  late _FakeLinks links;
  late SupportRepositoryImpl repository;

  setUp(() {
    links = _FakeLinks();
    repository = SupportRepositoryImpl(
      links: links,
      logger: Logger(level: Level.off),
    );
  });

  test('opens a letter to the author and the project page', () async {
    expect(await repository.openLink(SupportLink.email), isA<SuccessResult<void, SupportFailure>>());
    expect(await repository.openLink(SupportLink.project), isA<SuccessResult<void, SupportFailure>>());
    expect(links.opened, <String>[
      'mailto:revoockv@gmail.com?subject=Hitwave%20Cover',
      'https://github.com/revoockv/hitwave.cover',
    ]);
  });

  test('a refused link and an exception are failures of that link', () async {
    links.isAccepted = false;
    final Result<void, SupportFailure> refused = await repository.openLink(SupportLink.email);
    expect((refused as FailureResult<void, SupportFailure>).failure, SupportFailure.openMail);

    links.error = PlatformException(code: 'no_app');
    final Result<void, SupportFailure> thrown = await repository.openLink(SupportLink.project);
    expect((thrown as FailureResult<void, SupportFailure>).failure, SupportFailure.openProject);
  });
}
