import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/code_frame_model.dart';
import '../models/code_part_mask.dart';

/// Puts a text together from the QR codes of a `CodeEncoderDataSource`, read in any order and with gaps.
///
/// Every code is an equation over the parts; the parts are known as soon as there are as many independent equations as
/// parts (Gaussian elimination, adding is XOR).
final class CodeDecoderDataSource {
  static const int _maxTextSize = 64 * 1024 * 1024;
  static const String _damagedError = 'The codes do not fit together';

  final int _transferId;
  final int _length;

  /// Equations by the first part in them.
  final List<_Equation?> _equations;
  int _known = 0;

  CodeDecoderDataSource._(this._transferId, this._length, int partCount)
    : _equations = List<_Equation?>.filled(partCount, null);

  /// Starts the transfer [frame] belongs to.
  factory CodeDecoderDataSource.startingWith(CodeFrameModel frame) =>
      CodeDecoderDataSource._(frame.transferId, frame.length, frame.partCount);

  /// How many codes are needed.
  int get partCount => _equations.length;

  /// How many useful codes were read.
  int get knownCount => _known;

  /// Whether everything is here.
  bool get isComplete => _known == partCount;

  /// Whether [frame] belongs to this transfer.
  bool accepts(CodeFrameModel frame) => frame.transferId == _transferId && frame.length == _length;

  /// Adds what [frame] says; a code that says nothing new changes nothing.
  void add(CodeFrameModel frame) {
    final _Equation equation = _Equation(
      CodePartMask.of(transferId: _transferId, number: frame.number, partCount: partCount),
      Uint32List.sublistView(frame.part),
    );
    for (int i = 0; i < partCount; i++) {
      if (!CodePartMask.has(equation.mask, i)) continue;
      final _Equation? known = _equations[i];
      if (known == null) {
        _equations[i] = equation;
        _known++;
        return;
      }
      equation.mix(known);
    }
  }

  /// The text, when [isComplete]; throws [FormatException] when the codes do not fit together.
  String text() {
    for (int i = partCount - 1; i >= 0; i--) {
      final _Equation equation = _equations[i]!;
      for (int j = i + 1; j < partCount; j++) {
        if (CodePartMask.has(equation.mask, j)) equation.mix(_equations[j]!);
      }
    }
    final BytesBuilder builder = BytesBuilder(copy: false);
    for (final _Equation? equation in _equations) {
      builder.add(Uint8List.sublistView(equation!.part));
    }
    final Uint8List data = Uint8List.sublistView(builder.takeBytes(), 0, _length);
    if (getCrc32(data) != _transferId) throw const FormatException(_damagedError);
    return utf8.decode(const GZipDecoder().decodeBytes(data, maxOutputSize: _maxTextSize));
  }
}

/// The parts in [mask], mixed together, are [part].
final class _Equation {
  final Uint32List mask;
  final Uint32List part;

  const _Equation(this.mask, this.part);

  void mix(_Equation other) {
    CodePartMask.mix(mask, other.mask);
    CodePartMask.mix(part, other.part);
  }
}
