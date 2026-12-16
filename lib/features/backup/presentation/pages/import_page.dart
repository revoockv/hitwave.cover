import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/domain/entities/result.dart';
import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../sync/domain/entities/sync_summary.dart';
import '../../../sync/presentation/l10n/sync_texts.dart';
import '../../../sync/presentation/wrappers/sync_choice_wrapper.dart';
import '../../domain/entities/backup_failure.dart';
import '../../domain/entities/import_review.dart';
import '../di/backup_getters.dart';

/// What a backup file has to offer: the user ticks what to take from it, as in a synchronisation.
///
/// Pops the result of the import, or `null` when the user left without importing; leaving drops the opened backup.
final class ImportPage extends WatchingWidget {
  /// Backup status while the chosen changes are made.
  static const String _statusImporting = 'importing';

  /// The opened backup.
  final ImportReview review;

  /// Creates a new [ImportPage].
  const ImportPage({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final Translations t = context.t;
    final bool isImporting = watch(watchBackupStatusUseCase()).value == _statusImporting;
    return PopScope(
      canPop: !isImporting,
      onPopInvokedWithResult: _onPopped,
      child: Scaffold(
        appBar: AppBar(title: Text(t.song.importSongs)),
        body: isImporting
            ? const Center(child: CircularProgressIndicator())
            : SyncChoiceWrapper(
                changes: review.changes,
                texts: t.importChanges(review.fileName),
                onApplyPressed: (Set<String> chosen) => _onApplyPressed(context, chosen),
                onCancelPressed: () => Navigator.of(context).pop(),
              ),
      ),
    );
  }

  static void _onPopped(bool didPop, Result<SyncSummary, BackupFailure>? result) {
    if (didPop && result == null) cancelImportUseCase();
  }

  static Future<void> _onApplyPressed(BuildContext context, Set<String> chosen) async {
    final NavigatorState navigator = Navigator.of(context);
    final Result<SyncSummary, BackupFailure> result = await applyImportUseCase(chosen);
    if (!context.mounted) return;
    navigator.pop(result);
  }
}
