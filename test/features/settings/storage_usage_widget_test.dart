import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/settings/domain/entities/storage_usage.dart';
import 'package:hitwave.cover/features/settings/presentation/widgets/storage_usage_widget.dart';

void main() {
  final StorageUsageTexts texts = StorageUsageTexts(
    titleText: 'Storage',
    usedTextOf: (StorageUsage usage) => '${usage.usedBytes} of ${usage.quotaBytes}',
    nearlyFullText: 'Almost full',
    notKeptText: 'May be deleted',
  );

  Future<void> show(WidgetTester tester, StorageUsage usage) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StorageUsageWidget(usage: usage, texts: texts),
      ),
    ),
  );

  testWidgets('a kept storage with room shows only the space taken', (WidgetTester tester) async {
    await show(tester, const StorageUsage(usedBytes: 2, quotaBytes: 10, isQuotaGuessed: false, isKept: true));
    expect(find.text('2 of 10'), findsOneWidget);
    expect(find.text('Almost full'), findsNothing);
    expect(find.text('May be deleted'), findsNothing);
  });

  testWidgets('a nearly full storage that is not kept warns twice', (WidgetTester tester) async {
    await show(tester, const StorageUsage(usedBytes: 9, quotaBytes: 10, isQuotaGuessed: true, isKept: false));
    expect(find.text('Almost full'), findsOneWidget);
    expect(find.text('May be deleted'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });
}
