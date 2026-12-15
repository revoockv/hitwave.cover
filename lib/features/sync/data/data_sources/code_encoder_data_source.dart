import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/code_frame_model.dart';
import '../models/code_part_mask.dart';

/// Turns a text into an endless row of QR codes. The first codes carry its parts one by one; every later one mixes about
/// half of the parts, so it fills any gap of a reader that missed some, wherever the gap is.
final class CodeEncoderDataSource {
  static const String _tooBigError = 'Too much data for QR codes';

  final int _transferId;
  final int _length;
  final List<Uint32List> _parts;

  CodeEncoderDataSource._(this._transferId, this._length, this._parts);

  /// Prepares the codes of [text]; throws [FormatException] when there would be too many.
  factory CodeEncoderDataSource.of(String text) {
    final Uint8List data = const GZipEncoder().encodeBytes(utf8.encode(text));
    final int count = CodeFrameModel.partCountOf(data.length);
    if (count > CodeFrameModel.maxParts) throw const FormatException(_tooBigError);
    final Uint8List padded = Uint8List(count * CodeFrameModel.partSize)..setAll(0, data);
    return CodeEncoderDataSource._(getCrc32(data), data.length, <Uint32List>[
      for (int i = 0; i < count; i++)
        Uint32List.sublistView(padded, i * CodeFrameModel.partSize, (i + 1) * CodeFrameModel.partSize),
    ]);
  }

  /// How many codes carry everything once.
  int get partCount => _parts.length;

  /// The content of the code [number], from 0 on.
  Uint8List frame(int number) {
    final Uint32List mask = CodePartMask.of(transferId: _transferId, number: number, partCount: partCount);
    final Uint32List mixed = Uint32List(CodeFrameModel.partSize ~/ Uint32List.bytesPerElement);
    for (int i = 0; i < partCount; i++) {
      if (CodePartMask.has(mask, i)) CodePartMask.mix(mixed, _parts[i]);
    }
    return CodeFrameModel(
      transferId: _transferId,
      number: number,
      length: _length,
      part: Uint8List.sublistView(mixed),
    ).encode();
  }
}
