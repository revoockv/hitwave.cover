import 'package:flutter/foundation.dart' show ValueNotifier;

import '../../../vocal_enhance/domain/entities/enhance_setting.dart';

/// UI state of the enhancement settings: the value of the slider being dragged.
///
/// Knows nothing about use cases — the page stores the value when the drag ends.
final class EnhanceSettingsController {
  /// The setting under the finger, or `null` when no slider is dragged.
  final ValueNotifier<EnhanceSetting?> draftSettingController = ValueNotifier<EnhanceSetting?>(null);

  bool _isDisposed = false;

  /// Whether [dispose] was called; the page checks it after every `await`.
  bool get isDisposed => _isDisposed;

  /// Releases the notifier. Called by the page (`createOnce(..., dispose: ...)`).
  void dispose() {
    _isDisposed = true;
    draftSettingController.dispose();
  }
}
