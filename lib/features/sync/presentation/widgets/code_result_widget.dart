import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';

/// How a transfer by QR codes ended: an icon, a message and a button that closes the page. Dumb.
final class CodeResultWidget extends StatelessWidget {
  static const double _iconSize = 64;

  /// Icon of the result.
  final IconData icon;

  /// What happened.
  final String message;

  /// Label of the close button.
  final String closeLabel;

  /// Called by the close button.
  final VoidCallback onClosePressed;

  /// Creates a new [CodeResultWidget].
  const CodeResultWidget({
    super.key,
    required this.icon,
    required this.message,
    required this.closeLabel,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: _iconSize, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppTheme.spacingMedium),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppTheme.spacingLarge),
            FilledButton(onPressed: onClosePressed, child: Text(closeLabel)),
          ],
        ),
      ),
    );
  }
}
