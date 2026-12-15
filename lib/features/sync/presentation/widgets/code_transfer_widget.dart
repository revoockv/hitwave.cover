import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';

/// The texts of [CodeTransferWidget].
final class CodeTransferTexts {
  /// Title of the section.
  final String titleText;

  /// What it carries and when to use it.
  final String messageText;

  /// Label of the button that shows codes.
  final String sendLabel;

  /// Label of the button that reads codes.
  final String receiveLabel;

  /// Creates the texts.
  const CodeTransferTexts({
    required this.titleText,
    required this.messageText,
    required this.sendLabel,
    required this.receiveLabel,
  });
}

/// The section of the sync page about the transfer by changing QR codes. Dumb.
final class CodeTransferWidget extends StatelessWidget {
  /// The texts.
  final CodeTransferTexts texts;

  /// Called by the button that shows codes.
  final VoidCallback onSendPressed;

  /// Called by the button that reads codes.
  final VoidCallback onReceivePressed;

  /// Creates a new [CodeTransferWidget].
  const CodeTransferWidget({
    super.key,
    required this.texts,
    required this.onSendPressed,
    required this.onReceivePressed,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(texts.titleText, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppTheme.spacingSmall),
        Text(texts.messageText, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppTheme.spacingMedium),
        FilledButton.icon(onPressed: onSendPressed, icon: const Icon(Icons.qr_code_2), label: Text(texts.sendLabel)),
        const SizedBox(height: AppTheme.spacingSmall),
        OutlinedButton.icon(
          onPressed: onReceivePressed,
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(texts.receiveLabel),
        ),
      ],
    );
  }
}
