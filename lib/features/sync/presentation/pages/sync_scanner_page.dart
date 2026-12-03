import 'package:flutter/material.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/presentation/l10n/app_translations.dart';

/// Camera view that reads the sync QR code of the other device and closes with it.
final class SyncScannerPage extends WatchingWidget {
  static const String _codePrefix = 'hitwave-sync:';

  /// Creates a new [SyncScannerPage].
  const SyncScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Translations t = context.t;
    final ScannerController scannerController = createOnce(
      _createScannerController,
      dispose: _disposeScannerController,
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.sync.scanTitle)),
      body: BarcodeScanner(
        controller: scannerController,
        onDetect: (BarcodeCapture capture) => _onDetect(context, capture),
      ),
    );
  }

  static ScannerController _createScannerController() =>
      ScannerController(formats: <BarcodeFormat>{BarcodeFormat.qrCode});

  static void _disposeScannerController(ScannerController scannerController) => scannerController.dispose();

  /// Closes with the first sync code seen; other QR codes are ignored.
  void _onDetect(BuildContext context, BarcodeCapture capture) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    for (final Barcode barcode in capture.barcodes) {
      final String value = barcode.text;
      if (value.startsWith(_codePrefix)) {
        Navigator.of(context).pop(value);
        return;
      }
    }
  }
}
