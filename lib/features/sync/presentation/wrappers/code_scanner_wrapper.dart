import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:watch_it/watch_it.dart';

/// The camera that gives the content of every QR code it sees to [onCode], as fast as the codes change.
final class CodeScannerWrapper extends WatchingWidget {
  /// Called with the bytes of a code.
  final void Function(Uint8List bytes) onCode;

  /// Creates a new [CodeScannerWrapper].
  const CodeScannerWrapper({super.key, required this.onCode});

  @override
  Widget build(BuildContext context) {
    final ScannerController scannerController = createOnce(
      _createScannerController,
      dispose: _disposeScannerController,
    );
    // The whole picture is shown: only what is visible is read, and a code with a side cut off cannot be.
    return BarcodeScanner(controller: scannerController, onDetect: _onDetect, fit: BoxFit.contain);
  }

  static ScannerController _createScannerController() =>
      ScannerController(formats: <BarcodeFormat>{BarcodeFormat.qrCode}, scanWindow: const ScanWindow.full());

  static void _disposeScannerController(ScannerController scannerController) => scannerController.dispose();

  void _onDetect(BarcodeCapture capture) {
    for (final Barcode barcode in capture.barcodes) {
      onCode(barcode.bytes);
    }
  }
}
