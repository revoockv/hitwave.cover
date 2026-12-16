import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/lyrics/presentation/controllers/lyrics_page_controller.dart';

void main() {
  const double contentHeight = 3000;

  Future<LyricsPageController> pumpLyrics(WidgetTester tester, {double height = contentHeight}) async {
    final LyricsPageController lyricsPageController = LyricsPageController(lyrics: 'la');
    addTearDown(lyricsPageController.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          controller: lyricsPageController.lyricsScrollController,
          child: SizedBox(height: height, width: double.infinity),
        ),
      ),
    );
    return lyricsPageController;
  }

  Future<void> pumpFrames(WidgetTester tester, int count) async {
    for (int i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('the lyrics follow the finger while they scroll, then scroll on from there', (WidgetTester tester) async {
    final LyricsPageController lyricsPageController = await pumpLyrics(tester);
    lyricsPageController.startScrolling();
    await pumpFrames(tester, 10);

    final TestGesture finger = await tester.startGesture(const Offset(400, 500));
    for (int i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, -40));
      await pumpFrames(tester, 3);
    }
    final double dragged = lyricsPageController.lyricsScrollController.offset;
    expect(dragged, greaterThan(300));

    await pumpFrames(tester, 20);
    await finger.up();
    await pumpFrames(tester, 100);
    expect(lyricsPageController.lyricsScrollController.offset, greaterThan(dragged));
    expect(lyricsPageController.scrollingController.value, isTrue);

    lyricsPageController.stopScrolling();
    await tester.pump(const Duration(seconds: 4));
  });

  for (final int frameMs in <int>[8, 16, 100]) {
    testWidgets('the speed is pixels per second with a frame every $frameMs ms', (WidgetTester tester) async {
      final LyricsPageController lyricsPageController = await pumpLyrics(tester);
      lyricsPageController.speedController.value = 30;
      lyricsPageController.startScrolling();
      await tester.pump();
      for (int ms = 0; ms < 2000; ms += frameMs) {
        await tester.pump(Duration(milliseconds: frameMs));
      }

      expect(lyricsPageController.lyricsScrollController.offset, closeTo(60, 0.01));
      lyricsPageController.stopScrolling();
      await tester.pump(const Duration(seconds: 4));
    });
  }

  testWidgets('a long gap between frames does not make the lyrics jump', (WidgetTester tester) async {
    final LyricsPageController lyricsPageController = await pumpLyrics(tester);
    lyricsPageController.startScrolling();
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));

    expect(lyricsPageController.lyricsScrollController.offset, 10);
    lyricsPageController.stopScrolling();
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the end of the lyrics does not stop the practice, only the pause does', (WidgetTester tester) async {
    final LyricsPageController lyricsPageController = await pumpLyrics(tester, height: 610);
    lyricsPageController.startScrolling();
    await pumpFrames(tester, 300);

    expect(lyricsPageController.lyricsScrollController.offset, 10);
    expect(lyricsPageController.scrollingController.value, isTrue);

    lyricsPageController.stopScrolling();
    expect(lyricsPageController.scrollingController.value, isFalse);
    await tester.pump(const Duration(seconds: 4));
  });
}
