import 'package:flutter/foundation.dart' show ValueListenable;

import '../entities/storage_usage.dart';

/// The space the app takes in the storage of the browser.
abstract interface class StorageRepository {
  /// The space taken; `null` until it is measured, and always outside a browser, where no space is given.
  ValueListenable<StorageUsage?> watchUsage();

  /// Measures the space again.
  Future<void> refreshUsage();
}
