import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../domain/entities/code_receive_state.dart';
import '../../domain/entities/sync_change.dart';
import '../../domain/entities/sync_failure.dart';
import '../../domain/entities/sync_summary.dart';
import '../di/sync_getters.dart';
import '../l10n/sync_texts.dart';
import '../widgets/code_result_widget.dart';
import '../wrappers/code_scanner_wrapper.dart';
import '../wrappers/sync_choice_wrapper.dart';

/// Reads the changing QR codes of another device with the camera, then lets the user choose what to take.
final class ReceiveCodesPage extends WatchingWidget {
  /// Creates a new [ReceiveCodesPage].
  const ReceiveCodesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Translations t = context.t;
    callOnce((BuildContext context) => startReceivingCodesUseCase(), dispose: stopReceivingCodesUseCase.call);
    final CodeReceiveState state = watch(watchReceivedCodesUseCase()).value;
    void close() => Navigator.of(context).pop();
    return PopScope(
      canPop: state is! ApplyingCodesState,
      child: Scaffold(
        appBar: AppBar(title: Text(t.sync.codes.receive)),
        body: switch (state) {
          ReadingCodesState(:final double fraction) => Column(
            children: <Widget>[
              Expanded(child: CodeScannerWrapper(onCode: receiveCodeUseCase.call)),
              LinearProgressIndicator(value: fraction),
              Padding(
                padding: AppTheme.clearOfSystemBar(context, const EdgeInsets.all(AppTheme.spacingMedium)),
                child: Text(t.codeProgress(fraction), textAlign: TextAlign.center),
              ),
            ],
          ),
          ReviewCodesState(:final List<SyncChange> changes) when changes.isEmpty => CodeResultWidget(
            icon: Icons.check_circle_outline,
            message: t.sync.codes.nothingNew,
            closeLabel: t.sync.done,
            onClosePressed: close,
          ),
          ReviewCodesState(:final List<SyncChange> changes) => SyncChoiceWrapper(
            changes: changes,
            texts: t.codeChanges,
            onApplyPressed: applyReceivedCodesUseCase.call,
            onCancelPressed: close,
          ),
          ApplyingCodesState() => const Center(child: CircularProgressIndicator()),
          DoneCodesState(:final SyncSummary summary) => CodeResultWidget(
            icon: Icons.check_circle_outline,
            message: t.importResult(summary),
            closeLabel: t.sync.done,
            onClosePressed: close,
          ),
          FailedCodesState(:final SyncFailure failure) => CodeResultWidget(
            icon: Icons.error_outline,
            message: failure.text(t),
            closeLabel: t.sync.done,
            onClosePressed: close,
          ),
        },
      ),
    );
  }
}
