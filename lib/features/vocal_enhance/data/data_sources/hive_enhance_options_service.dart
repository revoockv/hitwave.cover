import 'package:hive_ce/hive_ce.dart';

import '../../../../core/data/data_sources/local_storage_service.dart';
import '../models/enhance_options_model.dart';

/// The enhancement options in their own Hive box.
final class HiveEnhanceOptionsService {
  static const String _boxName = 'vocal_enhance';
  static const String _key = 'options';

  final LocalStorageService _storage;

  Box<dynamic>? _box;

  /// Creates the service.
  HiveEnhanceOptionsService({required this._storage});

  /// Opens the box; returns this for `registerSingletonAsync`.
  Future<HiveEnhanceOptionsService> init() async {
    _box = await _storage.openBox(_boxName);
    return this;
  }

  /// The stored options, or `null` before they were first changed.
  EnhanceOptionsModel? read() => EnhanceOptionsModel.fromStored(_box!.get(_key));

  /// Stores [model].
  Future<void> write(EnhanceOptionsModel model) => _box!.put(_key, model.toMap());
}
