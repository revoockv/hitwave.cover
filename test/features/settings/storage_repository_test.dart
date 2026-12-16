import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/settings/data/data_sources/storage_estimate_data_source.dart';
import 'package:hitwave.cover/features/settings/data/models/storage_estimate_model.dart';
import 'package:hitwave.cover/features/settings/data/repositories/storage_repository_impl.dart';
import 'package:hitwave.cover/features/settings/domain/entities/storage_usage.dart';
import 'package:logger/logger.dart';

final class _FakeEstimates implements StorageEstimateDataSource {
  StorageEstimateModel? next;
  Exception? error;

  @override
  Future<StorageEstimateModel?> estimate() async {
    if (error case final Exception error) throw error;
    return next;
  }
}

void main() {
  const int megabyte = 1024 * 1024;
  late _FakeEstimates estimates;
  late StorageRepositoryImpl repository;

  setUp(() {
    estimates = _FakeEstimates();
    repository = StorageRepositoryImpl(
      estimates: estimates,
      logger: Logger(level: Level.off),
    );
  });

  tearDown(() => repository.dispose());

  test('the space is unknown until measured and outside a browser', () async {
    expect(repository.watchUsage().value, isNull);
    await repository.refreshUsage();
    expect(repository.watchUsage().value, isNull);
  });

  test('the space the browser tells', () async {
    estimates.next = const StorageEstimateModel(usedBytes: 300 * megabyte, quotaBytes: 1000 * megabyte, isKept: true);
    await repository.refreshUsage();
    final StorageUsage usage = repository.watchUsage().value!;
    expect(usage.usedBytes, 300 * megabyte);
    expect(usage.quotaBytes, 1000 * megabyte);
    expect(usage.isQuotaGuessed, isFalse);
    expect(usage.isKept, isTrue);
    expect(usage.share, closeTo(0.3, 0.001));
    expect(usage.isNearlyFull, isFalse);
  });

  test('a browser that does not tell its space is guessed to give 1 GB, and nearly full is warned', () async {
    estimates.next = const StorageEstimateModel(usedBytes: 900 * megabyte, quotaBytes: null, isKept: false);
    await repository.refreshUsage();
    final StorageUsage usage = repository.watchUsage().value!;
    expect(usage.quotaBytes, StorageRepositoryImpl.guessedQuota);
    expect(usage.isQuotaGuessed, isTrue);
    expect(usage.isNearlyFull, isTrue);
  });

  test('a failed measurement keeps the last one', () async {
    estimates.next = const StorageEstimateModel(usedBytes: 1, quotaBytes: 10, isKept: true);
    await repository.refreshUsage();
    estimates.error = Exception('no');
    await repository.refreshUsage();
    expect(repository.watchUsage().value!.usedBytes, 1);
  });

  test('more than the space given counts as full', () {
    const StorageUsage usage = StorageUsage(usedBytes: 20, quotaBytes: 10, isQuotaGuessed: false, isKept: true);
    expect(usage.share, 1);
  });
}
