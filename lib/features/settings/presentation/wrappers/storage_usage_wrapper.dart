import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../domain/entities/storage_usage.dart';
import '../widgets/storage_usage_widget.dart';

/// Gives [StorageUsageWidget] the space taken; shows nothing while it is unknown and outside a browser.
final class StorageUsageWrapper extends WatchingWidget {
  /// The space taken, `null` while unknown.
  final ValueListenable<StorageUsage?> usage;

  /// The texts.
  final StorageUsageTexts texts;

  /// Creates the wrapper.
  const StorageUsageWrapper({required this.usage, required this.texts, super.key});

  @override
  Widget build(BuildContext context) {
    final StorageUsage? value = watch(usage).value;
    if (value == null) return const SizedBox.shrink();
    return StorageUsageWidget(usage: value, texts: texts);
  }
}
