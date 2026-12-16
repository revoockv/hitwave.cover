import 'dart:typed_data';

/// The QR code of a transfer on the screen now.
final class ShownCode {
  /// Content of the code.
  final Uint8List bytes;

  /// How long it takes to show everything once.
  final Duration roundTime;

  /// Creates a [ShownCode].
  const ShownCode({required this.bytes, required this.roundTime});
}
