import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/domain/entities/result.dart';
import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../domain/entities/sync_state.dart';
import '../controllers/sync_page_controller.dart';
import '../di/sync_getters.dart';
import '../../domain/entities/sync_change.dart';
import '../wrappers/sync_choice_wrapper.dart';
import '../../domain/entities/sync_peer_kind.dart';
import '../widgets/sync_peer_dialog_widget.dart';
import '../widgets/sync_qr_widget.dart';
import 'receive_codes_page.dart';
import 'send_codes_page.dart';
import '../widgets/sync_summary_widget.dart';
import '../../domain/entities/sync_failure.dart';
import '../l10n/sync_texts.dart';

/// Synchronises the songs, covers, practice and history with another device: one shows a QR code, the other scans it.
/// “Show QR code” asks what the other device is: the app on the same Wi‑Fi syncs through the network (the code can
/// also be typed by hand), the web version and a device without the same Wi‑Fi get changing QR codes that carry the
/// data. “Scan QR code” reads either kind.
final class SyncPage extends WatchingWidget {
  static const String _codeHint = 'hitwave-sync:…';
  static const double _iconSize = 64;

  /// Creates a new [SyncPage].
  const SyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Translations t = context.t;
    final SyncPageController syncPageController = createOnce(
      _createSyncPageController,
      dispose: _disposeSyncPageController,
    );
    final SyncState state = watch(watchSyncStateUseCase()).value;
    final ThemeData theme = Theme.of(context);

    final Widget content = switch (state) {
      HostingSyncState(:final String code) => SyncQrWidget(
        code: code,
        texts: t.syncQr,
        onCopyPressed: () => _copy(ScaffoldMessenger.of(context), t, code),
        onCancelPressed: stopSyncUseCase.call,
      ),
      final SyncingSyncState syncing => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LinearProgressIndicator(value: syncing.fraction),
          const SizedBox(height: AppTheme.spacingMedium),
          Text(syncing.text(t), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        ],
      ),
      ReviewSyncState(:final List<SyncChange> changes, :final String peerName) => SyncChoiceWrapper(
        changes: changes,
        texts: t.syncChanges(peerName.isEmpty ? t.sync.anotherDevice : peerName),
        onApplyPressed: _apply,
        onCancelPressed: stopSyncUseCase.call,
      ),
      DoneSyncState(:final summary) => SyncSummaryWidget(
        texts: t.syncSummary(summary),
        onDonePressed: () => _onDonePressed(context),
      ),
      IdleSyncState() || FailedSyncState() => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Icon(Icons.sync, size: _iconSize, color: theme.colorScheme.primary),
          const SizedBox(height: AppTheme.spacingMedium),
          Text(t.sync.intro, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          if (state case final FailedSyncState failed) ...<Widget>[
            const SizedBox(height: AppTheme.spacingMedium),
            Text(
              failed.text(context.t),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: AppTheme.spacingLarge),
          FilledButton.icon(
            onPressed: () => _onShowPressed(context),
            icon: const Icon(Icons.qr_code_2),
            label: Text(t.sync.showQr),
          ),
          const SizedBox(height: AppTheme.spacingSmall),
          OutlinedButton.icon(
            onPressed: () => _scan(context),
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(t.sync.scanQr),
          ),
          if (isSyncSupportedUseCase()) ...<Widget>[
            const SizedBox(height: AppTheme.spacingLarge),
            Text(t.sync.orPaste, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
            const SizedBox(height: AppTheme.spacingSmall),
            TextField(
              controller: syncPageController.codeController,
              decoration: const InputDecoration(hintText: _codeHint, border: OutlineInputBorder()),
            ),
            const SizedBox(height: AppTheme.spacingSmall),
            OutlinedButton(onPressed: () => _connectTyped(syncPageController), child: Text(t.sync.connect)),
          ],
        ],
      ),
    };

    return PopScope(
      onPopInvokedWithResult: _onPopped,
      child: Scaffold(
        appBar: AppBar(title: Text(t.sync.title)),
        // The changes scroll on their own: there may be thousands.
        body: state is ReviewSyncState
            ? content
            : Center(
                child: SingleChildScrollView(
                  padding: AppTheme.clearOfSystemBar(context, const EdgeInsets.all(AppTheme.spacingLarge)),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
                    child: content,
                  ),
                ),
              ),
      ),
    );
  }

  static SyncPageController _createSyncPageController() => SyncPageController();

  static Future<void> _apply(Set<String> chosen) async {
    await applySyncChangesUseCase(chosen);
  }

  static void _disposeSyncPageController(SyncPageController syncPageController) => syncPageController.dispose();

  /// Leaving the page stops waiting for the other device (an exchange in progress goes on).
  static void _onPopped(bool didPop, Object? result) {
    if (watchSyncStateUseCase().value is SyncingSyncState) return;
    stopSyncUseCase();
  }

  static void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext context) => page));
  }

  /// Asks what the other device is, then shows the code of a sync over Wi‑Fi or the changing codes; the web version
  /// has only the codes, so it does not ask.
  Future<void> _onShowPressed(BuildContext context) async {
    final SyncPeerKind? kind = isSyncSupportedUseCase()
        ? await showDialog<SyncPeerKind>(
            context: context,
            builder: (BuildContext context) => SyncPeerDialogWidget(texts: context.t.syncPeer),
          )
        : SyncPeerKind.codes;
    if (!context.mounted) return;
    switch (kind) {
      case SyncPeerKind.app:
        await startSyncHostingUseCase();
      case SyncPeerKind.codes:
        _open(context, const SendCodesPage());
      case null:
        return;
    }
  }

  /// Opens the camera: changing codes are read there; the code of a sync over Wi‑Fi comes back and connects.
  Future<void> _scan(BuildContext context) async {
    final String? code = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute<String>(builder: (BuildContext context) => const ReceiveCodesPage()));
    if (code == null || !context.mounted) return;
    if (!isSyncSupportedUseCase()) {
      _showMessage(ScaffoldMessenger.of(context), context.t.sync.webCantConnect);
      return;
    }
    await _connect(code);
  }

  static void _showMessage(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<void> _connectTyped(SyncPageController syncPageController) =>
      _connect(syncPageController.codeController.text);

  static Future<void> _connect(String code) async {
    final Result<void, SyncFailure> result = await syncWithDeviceUseCase(code);
    if (result.isFailure) return; // The page shows the failure from the state.
  }

  static Future<void> _copy(ScaffoldMessengerState messenger, Translations t, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    messenger.showSnackBar(SnackBar(content: Text(t.sync.codeCopied)));
  }

  Future<void> _onDonePressed(BuildContext context) async {
    await stopSyncUseCase();
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }
}
