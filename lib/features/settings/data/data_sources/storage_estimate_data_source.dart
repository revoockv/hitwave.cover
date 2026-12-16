import 'package:universal_html/html.dart' as html;

import '../../../../core/data/data_sources/browser_files_data_source.dart';
import '../models/storage_estimate_model.dart';

/// Tells how much space the app takes.
abstract interface class StorageEstimateDataSource {
  /// The space taken, or `null` where no space is given (outside a browser).
  Future<StorageEstimateModel?> estimate();
}

/// [StorageEstimateDataSource] of a device, where the app has its folder and no quota.
final class NoStorageEstimateDataSource implements StorageEstimateDataSource {
  /// Creates a [NoStorageEstimateDataSource].
  const NoStorageEstimateDataSource();

  @override
  Future<StorageEstimateModel?> estimate() async => null;
}

/// [StorageEstimateDataSource] of a browser. Safari before 17 has no estimate: then the files are counted.
final class BrowserStorageEstimateDataSource implements StorageEstimateDataSource {
  static const String _usageKey = 'usage';
  static const String _quotaKey = 'quota';

  final BrowserFilesDataSource _files;

  /// Creates a [BrowserStorageEstimateDataSource].
  BrowserStorageEstimateDataSource({required this._files});

  @override
  Future<StorageEstimateModel?> estimate() async {
    final html.StorageManager? manager = html.window.navigator.storage;
    int? used;
    int? quota;
    bool isKept = false;
    try {
      final Map<String, dynamic>? estimate = await manager?.estimate();
      used = (estimate?[_usageKey] as num?)?.toInt();
      final int? given = (estimate?[_quotaKey] as num?)?.toInt();
      quota = given == null || given <= 0 ? null : given;
    } on Object catch (_) {
      // An older browser has no estimate.
    }
    try {
      isKept = await manager?.persisted() ?? false;
    } on Object catch (_) {
      // An older browser cannot tell; its data is not promised to stay.
    }
    return StorageEstimateModel(usedBytes: used ?? await _files.usedBytes(), quotaBytes: quota, isKept: isKept);
  }
}
