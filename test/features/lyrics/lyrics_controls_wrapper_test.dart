import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/lyrics/presentation/controllers/lyrics_page_controller.dart';
import 'package:hitwave.cover/features/lyrics/presentation/wrappers/lyrics_controls_wrapper.dart';

/// Width of the recording indicator with a 5-character time.
const double _indicatorWidth = 120;

void main() {
  for (final double width in <double>[320, 375, 560]) {
    testWidgets('the control panel fits a $width px wide screen while recording', (WidgetTester tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final LyricsPageController lyricsPageController = LyricsPageController(lyrics: 'la la');
      addTearDown(lyricsPageController.dispose);

      await _pumpControls(tester, lyricsPageController, canRecord: true);

      expect(tester.takeException(), isNull);
      expect(find.text('12:34'), findsOneWidget);
      expect(find.text('10 px/s'), findsOneWidget);
    });
  }

  testWidgets('without recording (the web) only the scrolling and the practice are offered', (
    WidgetTester tester,
  ) async {
    final LyricsPageController lyricsPageController = LyricsPageController(lyrics: 'la la');
    addTearDown(lyricsPageController.dispose);

    await _pumpControls(tester, lyricsPageController, canRecord: false);

    expect(find.text('Тренування'), findsOneWidget);
    expect(find.text('Запис'), findsNothing);
    expect(find.text('Обрізати тишу'), findsNothing);
    expect(find.byIcon(Icons.settings_voice_outlined), findsNothing);
  });
}

/// Shows the control panel at the bottom of the screen.
Future<void> _pumpControls(
  WidgetTester tester,
  LyricsPageController lyricsPageController, {
  required bool canRecord,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: LyricsControlsWrapper(
            lyricsPageController: lyricsPageController,
            canRecord: canRecord,
            onSpeedChosen: (double _) {},
            onLeadInChosen: (double _) {},
            leadInLabel: 'Відступ',
            speedLabel: 'Швидкість',
            speedTextOf: (int speed) => '$speed px/s',
            stopLabel: 'Пауза',
            startLabel: 'Старт',
            stopRecordingLabel: 'Зупинити запис',
            recordLabel: 'Запис',
            trimSilenceLabel: 'Обрізати тишу',
            countPracticeLabel: 'Тренування',
            onPlayPressed: () {},
            microphoneLabel: 'Мікрофон: Як у системі',
            onMicrophonePressed: () {},
            isRecording: canRecord,
            // As wide as RecordingIndicatorWidget: the dot, the time and the level bar.
            recordingIndicator: const SizedBox(width: _indicatorWidth, child: Text('12:34')),
          ),
        ),
      ),
    ),
  );
}
