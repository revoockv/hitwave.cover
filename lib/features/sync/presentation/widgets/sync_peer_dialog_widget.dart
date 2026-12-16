import 'package:flutter/material.dart';

import '../../domain/entities/sync_peer_kind.dart';

/// The texts of [SyncPeerDialogWidget].
final class SyncPeerDialogTexts {
  /// The question.
  final String titleText;

  /// The name of an app on the same Wi‑Fi.
  final String appLabel;

  /// What goes with an app on the same Wi‑Fi.
  final String appHint;

  /// The name of the web version or a device without the same Wi‑Fi.
  final String codesLabel;

  /// What goes with the changing codes.
  final String codesHint;

  /// Creates the texts.
  const SyncPeerDialogTexts({
    required this.titleText,
    required this.appLabel,
    required this.appHint,
    required this.codesLabel,
    required this.codesHint,
  });
}

/// Asks what the other device is before a QR code is shown; closes with the chosen [SyncPeerKind], or `null`.
///
/// Dumb: the texts come from above.
final class SyncPeerDialogWidget extends StatelessWidget {
  /// The texts.
  final SyncPeerDialogTexts texts;

  /// Creates the dialog.
  const SyncPeerDialogWidget({required this.texts, super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Text(texts.titleText),
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.wifi),
          title: Text(texts.appLabel),
          subtitle: Text(texts.appHint),
          onTap: () => _choose(context, SyncPeerKind.app),
        ),
        ListTile(
          leading: const Icon(Icons.qr_code_2),
          title: Text(texts.codesLabel),
          subtitle: Text(texts.codesHint),
          onTap: () => _choose(context, SyncPeerKind.codes),
        ),
      ],
    );
  }

  static void _choose(BuildContext context, SyncPeerKind kind) => Navigator.of(context).pop(kind);
}
