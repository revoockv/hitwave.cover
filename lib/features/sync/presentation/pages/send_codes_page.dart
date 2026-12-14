import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/domain/entities/result.dart';
import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../domain/entities/shown_code.dart';
import '../../domain/entities/sync_failure.dart';
import '../di/sync_getters.dart';
import '../l10n/sync_texts.dart';
import '../widgets/data_code_widget.dart';

/// Shows the library as changing QR codes for the camera of another device, until it is closed.
final class SendCodesPage extends WatchingWidget {
  /// Creates a new [SendCodesPage].
  const SendCodesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Translations t = context.t;
    final ThemeData theme = Theme.of(context);
    final Result<void, SyncFailure> started = createOnce(startSendingCodesUseCase.call, dispose: _stop);
    final ShownCode? code = watch(watchShownCodeUseCase()).value;
    return Scaffold(
      appBar: AppBar(title: Text(t.sync.codes.send)),
      body: Center(
        child: SingleChildScrollView(
          padding: AppTheme.clearOfSystemBar(context, const EdgeInsets.all(AppTheme.spacingMedium)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (started case FailureResult<void, SyncFailure>(:final SyncFailure failure))
                Text(failure.text(t), textAlign: TextAlign.center),
              if (code != null) ...<Widget>[
                DataCodeWidget(bytes: code.bytes),
                const SizedBox(height: AppTheme.spacingMedium),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
                  child: Text(
                    t.codeSendHint(code.roundTime),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
              const SizedBox(height: AppTheme.spacingMedium),
              FilledButton(onPressed: () => _close(context), child: Text(t.sync.done)),
            ],
          ),
        ),
      ),
    );
  }

  static void _close(BuildContext context) => Navigator.of(context).pop();

  static void _stop(Result<void, SyncFailure> started) => stopSendingCodesUseCase();
}
