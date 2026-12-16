import 'dart:typed_data';

import '../models/pcm_samples_model.dart';
import 'flac_bits.dart';

/// Reads a FLAC file into its samples, checking the checksum of every frame.
///
/// Reads every kind of subframe of the format (constant, verbatim, fixed and LPC prediction, wasted bits) and every
/// way of storing two channels, so it reads FLAC files of other programs too. Only calculates, so it runs in an
/// isolate and in the audio worker of the web version.
abstract final class FlacDecoder {
  /// The first bytes of a FLAC file.
  static const String magic = 'fLaC';
  static const int _magicSize = 4;
  static const int _streamInfoType = 0;
  static const int _blockTypeBits = 7;
  static const int _blockLengthBits = 24;
  static const int _blockSizeBits = 16;
  static const int _frameSizeBits = 24;
  static const int _sampleRateBits = 20;
  static const int _channelBits = 3;
  static const int _sampleBits = 5;
  static const int _totalHighBits = 4;
  static const int _totalLowBits = 32;
  static const int _md5Bytes = 16;

  static const int _syncBits = 15;
  static const int _sync = 0x7FFC;
  static const int _codeBits = 4;
  static const int _sampleSizeBits = 3;
  static const int _crc8Bits = 8;
  static const int _crc16Bits = 16;
  static const int _byteBits = 8;
  static const int _wordBits = 16;
  static const int _utf8LeadingOne = 0x80;
  static const int _utf8ContinuationMask = 0xC0;
  static const int _maxUtf8Bytes = 7;

  static const int _blockSize192 = 1;
  static const int _blockSize576 = 576;
  static const int _blockSize576Last = 5;
  static const int _blockSize8Bit = 6;
  static const int _blockSize16Bit = 7;
  static const int _blockSize256 = 256;
  static const int _blockSize256First = 8;
  static const int _size192 = 192;

  static const int _rateKiloHertz = 12;
  static const int _rateHertz = 13;
  static const int _rateTensOfHertz = 14;
  static const int _rateInvalid = 15;
  static const List<int> _sampleSizes = <int>[0, 8, 12, 0, 16, 20, 24, 32];

  static const int _independentLast = 7;
  static const int _leftSide = 8;
  static const int _sideRight = 9;
  static const int _midSide = 10;

  static const int _typeBits = 6;
  static const int _constant = 0;
  static const int _verbatim = 1;
  static const int _fixedFirst = 8;
  static const int _fixedLast = 12;
  static const int _lpcFirst = 32;
  static const int _precisionBits = 4;
  static const int _precisionInvalid = 15;
  static const int _shiftBits = 5;

  static const int _methodBits = 2;
  static const int _partitionOrderBits = 4;
  static const int _riceParameterBits = 4;
  static const int _rice2ParameterBits = 5;
  static const int _riceEscape = 15;
  static const int _rice2Escape = 31;
  static const int _escapeBits = 5;

  static const int _fixed3 = 3;
  static const int _fixed4 = 4;
  static const int _fixed6 = 6;

  static const String _notFlacError = 'Not a FLAC file';
  static const String _noInfoError = 'The FLAC file has no STREAMINFO';
  static const String _syncError = 'A FLAC frame is out of step';
  static const String _headerError = 'A FLAC frame header is damaged';
  static const String _frameError = 'A FLAC frame is damaged';
  static const String _formatError = 'Only 16- and 24-bit FLAC is read';

  /// Whether [bytes] start like a FLAC file.
  static bool isFlac(Uint8List bytes) =>
      bytes.length >= _magicSize && String.fromCharCodes(bytes, 0, _magicSize) == magic;

  /// The samples of the FLAC file [bytes]; throws a [FormatException] for a damaged one.
  static PcmSamplesModel decode(Uint8List bytes) {
    if (!isFlac(bytes)) throw const FormatException(_notFlacError);
    final FlacBitReader reader = FlacBitReader(bytes, start: _magicSize);
    _StreamInfo? info;
    bool last = false;
    while (!last) {
      last = reader.bits(1) == 1;
      final int type = reader.bits(_blockTypeBits);
      final int length = reader.bits(_blockLengthBits);
      if (type == _streamInfoType) {
        info = _readStreamInfo(reader);
      } else {
        reader.skipBytes(length);
      }
    }
    if (info == null) throw const FormatException(_noInfoError);
    if (!PcmSamplesModel.supportedBits.contains(info.bitsPerSample)) throw const FormatException(_formatError);
    final _Samples samples = _Samples(info.channels, info.totalSamples);
    while (!reader.isAtEnd) {
      _readFrame(reader, bytes, info, samples);
    }
    return PcmSamplesModel(sampleRate: info.sampleRate, bitsPerSample: info.bitsPerSample, channels: samples.take());
  }

  static _StreamInfo _readStreamInfo(FlacBitReader reader) {
    reader
      ..bits(_blockSizeBits)
      ..bits(_blockSizeBits)
      ..bits(_frameSizeBits)
      ..bits(_frameSizeBits);
    final int sampleRate = reader.bits(_sampleRateBits);
    final int channels = reader.bits(_channelBits) + 1;
    final int bits = reader.bits(_sampleBits) + 1;
    final int high = reader.bits(_totalHighBits);
    final int total = high * FlacBits.powers[_totalLowBits] + reader.bits(_totalLowBits);
    reader.skipBytes(_md5Bytes);
    return _StreamInfo(sampleRate: sampleRate, channels: channels, bitsPerSample: bits, totalSamples: total);
  }

  static void _readFrame(FlacBitReader reader, Uint8List bytes, _StreamInfo info, _Samples samples) {
    final int start = reader.byteOffset;
    if (reader.bits(_syncBits) != _sync) throw const FormatException(_syncError);
    reader.bits(1);
    final int sizeCode = reader.bits(_codeBits);
    final int rateCode = reader.bits(_codeBits);
    final int channelCode = reader.bits(_codeBits);
    final int bitsCode = reader.bits(_sampleSizeBits);
    if (reader.bits(1) != 0 || rateCode == _rateInvalid || channelCode > _midSide) {
      throw const FormatException(_headerError);
    }
    _skipUtf8(reader);
    final int blockSize = switch (sizeCode) {
      _blockSize192 => _size192,
      _blockSize8Bit => reader.bits(_byteBits) + 1,
      _blockSize16Bit => reader.bits(_wordBits) + 1,
      >= _blockSize256First => _blockSize256 << (sizeCode - _blockSize256First),
      >= 2 && <= _blockSize576Last => _blockSize576 << (sizeCode - 2),
      _ => throw const FormatException(_headerError),
    };
    switch (rateCode) {
      case _rateKiloHertz:
        reader.bits(_byteBits);
      case _rateHertz || _rateTensOfHertz:
        reader.bits(_wordBits);
    }
    final int bits = _sampleSizes[bitsCode] == 0 ? info.bitsPerSample : _sampleSizes[bitsCode];
    final int headerEnd = reader.byteOffset;
    if (reader.bits(_crc8Bits) != FlacBits.crc8(Uint8List.sublistView(bytes, start, headerEnd))) {
      throw const FormatException(_headerError);
    }
    final int channels = channelCode <= _independentLast ? channelCode + 1 : 2;
    if (channels != info.channels || bits != info.bitsPerSample) throw const FormatException(_formatError);
    final List<Int32List> decoded = <Int32List>[
      for (int channel = 0; channel < channels; channel++)
        _readSubframe(reader, blockSize, bits + (_isSide(channelCode, channel) ? 1 : 0)),
    ];
    reader.align();
    final int frameEnd = reader.byteOffset;
    if (reader.bits(_crc16Bits) != FlacBits.crc16(Uint8List.sublistView(bytes, start, frameEnd))) {
      throw const FormatException(_frameError);
    }
    _decorrelate(channelCode, decoded);
    samples.add(decoded);
  }

  static bool _isSide(int channelCode, int channel) => switch (channelCode) {
    _leftSide || _midSide => channel == 1,
    _sideRight => channel == 0,
    _ => false,
  };

  static void _decorrelate(int channelCode, List<Int32List> channels) {
    if (channelCode <= _independentLast) return;
    final Int32List first = channels[0];
    final Int32List second = channels[1];
    for (int i = 0; i < first.length; i++) {
      switch (channelCode) {
        case _leftSide:
          second[i] = first[i] - second[i];
        case _sideRight:
          first[i] = first[i] + second[i];
        default:
          final int side = second[i];
          final int mid = first[i] * 2 + (side & 1);
          first[i] = (mid + side) ~/ 2;
          second[i] = (mid - side) ~/ 2;
      }
    }
  }

  /// Skips the number of the frame: the frames follow each other, so it is not needed.
  static void _skipUtf8(FlacBitReader reader) {
    final int first = reader.bits(_byteBits);
    int extra = 0;
    for (int mask = _utf8LeadingOne; first & mask != 0; mask >>>= 1) {
      extra++;
    }
    if (extra == 1 || extra > _maxUtf8Bytes) throw const FormatException(_headerError);
    for (int i = 1; i < extra; i++) {
      if (reader.bits(_byteBits) & _utf8ContinuationMask != _utf8LeadingOne) {
        throw const FormatException(_headerError);
      }
    }
  }

  static Int32List _readSubframe(FlacBitReader reader, int blockSize, int subframeBits) {
    if (reader.bits(1) != 0) throw const FormatException(_frameError);
    final int type = reader.bits(_typeBits);
    int wasted = 0;
    if (reader.bits(1) == 1) wasted = reader.unary() + 1;
    final int bits = subframeBits - wasted;
    final Int32List samples = Int32List(blockSize);
    if (type == _constant) {
      samples.fillRange(0, blockSize, reader.signed(bits));
    } else if (type == _verbatim) {
      for (int i = 0; i < blockSize; i++) {
        samples[i] = reader.signed(bits);
      }
    } else if (type >= _fixedFirst && type <= _fixedLast) {
      final int order = type - _fixedFirst;
      for (int i = 0; i < order; i++) {
        samples[i] = reader.signed(bits);
      }
      _readResidual(reader, samples, order);
      _restoreFixed(samples, order);
    } else if (type >= _lpcFirst) {
      final int order = type - _lpcFirst + 1;
      for (int i = 0; i < order; i++) {
        samples[i] = reader.signed(bits);
      }
      final int precisionCode = reader.bits(_precisionBits);
      if (precisionCode == _precisionInvalid) throw const FormatException(_frameError);
      final int shift = reader.signed(_shiftBits);
      if (shift < 0) throw const FormatException(_frameError);
      final Int32List coefficients = Int32List(order);
      for (int i = 0; i < order; i++) {
        coefficients[i] = reader.signed(precisionCode + 1);
      }
      _readResidual(reader, samples, order);
      _restoreLpc(samples, order, coefficients, shift);
    } else {
      throw const FormatException(_frameError);
    }
    if (wasted > 0) {
      final int factor = FlacBits.powers[wasted];
      for (int i = 0; i < blockSize; i++) {
        samples[i] *= factor;
      }
    }
    return samples;
  }

  /// Reads the residual of a subframe into [samples] after the [order] warm-up samples.
  static void _readResidual(FlacBitReader reader, Int32List samples, int order) {
    final int method = reader.bits(_methodBits);
    if (method > 1) throw const FormatException(_frameError);
    final int parameterBits = method == 0 ? _riceParameterBits : _rice2ParameterBits;
    final int escape = method == 0 ? _riceEscape : _rice2Escape;
    final int partitionOrder = reader.bits(_partitionOrderBits);
    final int partitions = 1 << partitionOrder;
    final int partitionSize = samples.length >> partitionOrder;
    if (partitionSize << partitionOrder != samples.length || partitionSize < order) {
      throw const FormatException(_frameError);
    }
    final List<int> powers = FlacBits.powers;
    int at = order;
    for (int partition = 0; partition < partitions; partition++) {
      final int count = partition == 0 ? partitionSize - order : partitionSize;
      final int parameter = reader.bits(parameterBits);
      if (parameter == escape) {
        final int raw = reader.bits(_escapeBits);
        for (int i = 0; i < count; i++) {
          samples[at++] = reader.signed(raw);
        }
        continue;
      }
      final int scale = powers[parameter];
      for (int i = 0; i < count; i++) {
        final int folded = reader.unary() * scale + reader.bits(parameter);
        samples[at++] = folded.isEven ? folded ~/ 2 : -((folded + 1) ~/ 2);
      }
    }
  }

  static void _restoreFixed(Int32List x, int order) {
    for (int i = order; i < x.length; i++) {
      x[i] += switch (order) {
        0 => 0,
        1 => x[i - 1],
        2 => 2 * x[i - 1] - x[i - 2],
        _fixed3 => _fixed3 * (x[i - 1] - x[i - 2]) + x[i - _fixed3],
        _ => _fixed4 * (x[i - 1] + x[i - _fixed3]) - _fixed6 * x[i - 2] - x[i - _fixed4],
      };
    }
  }

  static void _restoreLpc(Int32List x, int order, Int32List coefficients, int shift) {
    final int divisor = FlacBits.powers[shift];
    for (int i = order; i < x.length; i++) {
      int sum = 0;
      for (int j = 0; j < order; j++) {
        sum += coefficients[j] * x[i - 1 - j];
      }
      x[i] += floorDivide(sum, divisor);
    }
  }

  /// [value] divided by [divisor] (a power of two) rounded down: an arithmetic right shift that also works past 32
  /// bits in the web version.
  static int floorDivide(int value, int divisor) =>
      value >= 0 ? value ~/ divisor : -((-value + divisor - 1) ~/ divisor);
}

/// What STREAMINFO says about a FLAC stream.
final class _StreamInfo {
  final int sampleRate;
  final int channels;
  final int bitsPerSample;
  final int totalSamples;

  const _StreamInfo({
    required this.sampleRate,
    required this.channels,
    required this.bitsPerSample,
    required this.totalSamples,
  });
}

/// The decoded samples, collected frame by frame.
final class _Samples {
  final List<Int32List> _channels;
  int _length = 0;

  _Samples(int channels, int total) : _channels = <Int32List>[for (int i = 0; i < channels; i++) Int32List(total)];

  void add(List<Int32List> frame) {
    final int size = frame.first.length;
    for (int channel = 0; channel < _channels.length; channel++) {
      if (_length + size > _channels[channel].length) {
        final int grown = (_length + size) * 2;
        _channels[channel] = Int32List(grown)..setRange(0, _length, _channels[channel]);
      }
      _channels[channel].setRange(_length, _length + size, frame[channel]);
    }
    _length += size;
  }

  List<Int32List> take() => <Int32List>[
    for (final Int32List channel in _channels)
      channel.length == _length ? channel : Int32List.fromList(Int32List.sublistView(channel, 0, _length)),
  ];
}
