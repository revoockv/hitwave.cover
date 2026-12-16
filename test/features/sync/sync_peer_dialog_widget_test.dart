import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_peer_kind.dart';
import 'package:hitwave.cover/features/sync/presentation/widgets/sync_peer_dialog_widget.dart';

void main() {
  const SyncPeerDialogTexts texts = SyncPeerDialogTexts(
    titleText: 'What is the other device?',
    appLabel: 'App',
    appHint: 'Covers too',
    codesLabel: 'Web',
    codesHint: 'No covers',
  );

  Future<SyncPeerKind?> choose(WidgetTester tester, String label) async {
    SyncPeerKind? chosen;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async => chosen = await showDialog<SyncPeerKind>(
              context: context,
              builder: (BuildContext context) => const SyncPeerDialogWidget(texts: texts),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('What is the other device?'), findsOneWidget);
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
    return chosen;
  }

  testWidgets('the app on the same Wi‑Fi is a sync through the network', (WidgetTester tester) async {
    expect(await choose(tester, 'App'), SyncPeerKind.app);
  });

  testWidgets('the web version is a transfer by codes', (WidgetTester tester) async {
    expect(await choose(tester, 'Web'), SyncPeerKind.codes);
  });
}
