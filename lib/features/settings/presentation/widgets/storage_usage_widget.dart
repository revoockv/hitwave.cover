import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';
import '../../domain/entities/storage_usage.dart';

/// The texts of [StorageUsageWidget].
final class StorageUsageTexts {
  /// Title of the line.
  final String titleText;

  /// How much space is taken, e.g. "340 MB of 1.2 GB used".
  final String Function(StorageUsage usage) usedTextOf;

  /// The warning shown when the space is nearly full.
  final String nearlyFullText;

  /// The note shown when the browser may delete the data.
  final String notKeptText;

  /// Creates the texts.
  const StorageUsageTexts({
    required this.titleText,
    required this.usedTextOf,
    required this.nearlyFullText,
    required this.notKeptText,
  });
}

/// The space the app takes in the browser: a line with a bar, a warning when it is nearly full and a note when the
/// browser may delete the data.
///
/// Dumb: the space and the texts come from above.
final class StorageUsageWidget extends StatelessWidget {
  /// The space taken.
  final StorageUsage usage;

  /// The texts.
  final StorageUsageTexts texts;

  /// Creates the line.
  const StorageUsageWidget({required this.usage, required this.texts, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color? warningColor = usage.isNearlyFull ? theme.colorScheme.error : null;
    final TextStyle? noteStyle = theme.textTheme.bodySmall;
    return ListTile(
      leading: Icon(usage.isNearlyFull ? Icons.warning_amber_rounded : Icons.storage_outlined, color: warningColor),
      title: Text(texts.titleText),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(texts.usedTextOf(usage)),
          const SizedBox(height: AppTheme.spacingTiny),
          LinearProgressIndicator(value: usage.share, color: warningColor),
          if (usage.isNearlyFull) ...<Widget>[
            const SizedBox(height: AppTheme.spacingTiny),
            Text(texts.nearlyFullText, style: noteStyle?.copyWith(color: warningColor)),
          ],
          if (!usage.isKept) ...<Widget>[
            const SizedBox(height: AppTheme.spacingTiny),
            Text(texts.notKeptText, style: noteStyle),
          ],
        ],
      ),
    );
  }
}
