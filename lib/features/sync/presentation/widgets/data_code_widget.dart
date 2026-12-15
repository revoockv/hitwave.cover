import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:qr/qr.dart';
import 'package:qr_flutter/qr_flutter.dart' show QrImageView;

import '../../../../core/presentation/theme.dart';

/// A QR code with binary data, as big as the width allows so that a camera reads it easily. Dumb.
final class DataCodeWidget extends StatelessWidget {
  static const double _maxSize = 480;
  static const Color _background = Color(0xFFFFFFFF);

  /// Content of the code.
  final Uint8List bytes;

  /// Creates a new [DataCodeWidget].
  const DataCodeWidget({super.key, required this.bytes});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxSize),
      child: AspectRatio(
        aspectRatio: 1,
        child: QrImageView.withQr(
          qr: QrCode.fromUint8List(data: bytes, errorCorrectLevel: QrErrorCorrectLevel.L),
          backgroundColor: _background,
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
        ),
      ),
    );
  }
}
