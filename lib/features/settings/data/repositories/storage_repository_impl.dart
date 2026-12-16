import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../../../../core/domain/entities/disposable_resource.dart';
import '../../domain/entities/storage_usage.dart';
import '../../domain/repositories/storage_repository.dart';
import '../data_sources/storage_estimate_data_source.dart';
import '../models/storage_estimate_model.dart';

/// [StorageRepository] on what the browser says about its storage.
final class StorageRepositoryImpl implements StorageRepository, DisposableResource {
  /// The space guessed when the browser does not tell it: iPhones before iOS 17 give a site about 1 GB.
  static const int guessedQuota = 1024 * 1024 * 1024;
  static const String _refreshLog = 'RefreshStorageUsage: failure — ';

  final StorageEstimateDataSource _estimates;
  final Logger _logger;
  final ValueNotifier<StorageUsage?> _usage = ValueNotifier<StorageUsage?>(null);

  /// Creates a [StorageRepositoryImpl].
  StorageRepositoryImpl({required this._estimates, required this._logger});

  @override
  ValueListenable<StorageUsage?> watchUsage() => _usage;

  @override
  Future<void> refreshUsage() async {
    try {
      final StorageEstimateModel? estimate = await _estimates.estimate();
      _usage.value = estimate?.toEntity(guessedQuota: guessedQuota);
    } on Exception catch (e) {
      // The line is left as it was: nothing the user can do about it.
      _logger.e('$_refreshLog$e');
    }
  }

  @override
  void dispose() => _usage.dispose();
}
