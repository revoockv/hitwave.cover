import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// How long a frame may take before the test draws it itself.
const Duration _engineGrace = Duration(milliseconds: 250);

/// How far a frame drawn here stays behind the engine's clock, so a late engine frame never goes back in time.
const Duration _behindEngine = Duration(milliseconds: 100);

/// The time stamp of the last frame the engine drew, and the time since it.
Duration? _lastEngineStamp;
final Stopwatch _sinceEngineFrame = Stopwatch();

/// Waits for [pumped], a frame asked from the engine (`tester.pump` or `pumpWidget`), and draws that frame here
/// when the engine does not: macOS gives no frames to a window that is not in front ("Failed to foreground
/// app"), and the test would wait for ever.
///
/// A frame drawn here is stamped with the engine's clock as it would be now, less [_behindEngine], and never
/// before the frame before it: animations go on, and the time never runs back when the engine draws again.
Future<void> _drawIfStuck(WidgetTester tester, Future<void> pumped, Duration step) async {
  final LiveTestWidgetsFlutterBinding binding = tester.binding as LiveTestWidgetsFlutterBinding;
  bool done = false;
  unawaited(pumped.then((_) => done = true));
  await Future.any(<Future<void>>[pumped, Future<void>.delayed(step + _engineGrace)]);
  if (done) {
    _lastEngineStamp = binding.currentSystemFrameTimeStamp;
    _sinceEngineFrame
      ..reset()
      ..start();
    return;
  }
  final Duration previous = binding.currentSystemFrameTimeStamp;
  final Duration engineNow = (_lastEngineStamp ?? previous) + _sinceEngineFrame.elapsed - _behindEngine;
  try {
    binding
      ..handleBeginFrame(engineNow > previous ? engineNow : previous)
      ..handleDrawFrame();
  } on StateError {
    // The engine began its own frame meanwhile: that frame ends the pump.
  }
  await pumped;
}

/// `tester.pump(step)` that does not hang behind a hidden window.
Future<void> pumpFrame(WidgetTester tester, Duration step) => _drawIfStuck(tester, tester.pump(step), step);

/// `tester.pumpWidget(widget)` that does not hang behind a hidden window.
Future<void> pumpWidgetFrame(WidgetTester tester, Widget widget) =>
    _drawIfStuck(tester, tester.pumpWidget(widget), Duration.zero);
