import 'dart:typed_data';

import 'package:archive/archive.dart';

/// A ZIP written into memory part by part: [takePart] gives what was written since the last call and lets go of it, so
/// a big archive never sits in memory as a whole.
final class PartsOutputStream extends OutputStream {
  BytesBuilder _part = BytesBuilder(copy: false);
  int _taken = 0;

  /// Creates a [PartsOutputStream].
  PartsOutputStream() : super(byteOrder: ByteOrder.littleEndian);

  /// Bytes written so far, the taken parts included.
  @override
  int get length => _taken + _part.length;

  /// What was written since the last call.
  Uint8List takePart() {
    _taken += _part.length;
    final Uint8List part = _part.takeBytes();
    return part;
  }

  @override
  void clear() {
    _part = BytesBuilder(copy: false);
    _taken = 0;
  }

  @override
  void flush() {}

  @override
  void writeByte(int value) => _part.addByte(value);

  @override
  void writeBytes(List<int> bytes, {int? length}) =>
      _part.add(Uint8List.fromList(length == null ? bytes : bytes.sublist(0, length)));

  @override
  void writeStream(InputStream stream) => writeBytes(stream.toUint8List());

  @override
  Uint8List subset(int start, [int? end]) =>
      Uint8List.sublistView(_part.toBytes(), start - _taken, end == null ? null : end - _taken);
}
