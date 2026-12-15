import 'dart:math' as math;
import 'dart:typed_data';

import '../models/pcm_samples_model.dart';
import 'flac_bits.dart';
import 'flac_decoder.dart';

/// Writes samples as a FLAC file: lossless, about half the size of a WAV file for a sung take.
///
/// Every block of 4096 samples takes the smallest of a constant, the samples as they are, a fixed prediction and an
/// LPC prediction (up to order 8), with Rice codes in partitions; two channels are also tried as left/side, side/right
/// and mid/side. That is about what the reference encoder does at its default level. Only calculates, so it runs in
/// an isolate and in the audio worker of the web version.
abstract final class FlacEncoder {
  static const int _blockSize = 4096;
  static const int _blockSizeCode = 12;
  static const int _blockSize8BitCode = 6;
  static const int _blockSize16BitCode = 7;
  static const int _smallBlock = 256;
  static const int _maxChannels = 8;
  static const int _maxSampleRate = 655350;

  static const int _streamInfoLength = 34;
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

  static const int _frameSync = 0xFFF8;
  static const int _syncBits = 16;
  static const int _codeBits = 4;
  static const int _sampleSizeBits = 3;
  static const int _byteBits = 8;
  static const int _wordBits = 16;
  static const Map<int, int> _rateCodes = <int, int>{
    88200: 1,
    176400: 2,
    192000: 3,
    8000: 4,
    16000: 5,
    22050: 6,
    24000: 7,
    32000: 8,
    44100: 9,
    48000: 10,
    96000: 11,
  };
  static const Map<int, int> _sampleSizeCodes = <int, int>{16: 4, 24: 6};
  static const int _leftSide = 8;
  static const int _sideRight = 9;
  static const int _midSide = 10;

  static const int _utf8OneByte = 0x80;
  static const int _utf8ContinuationBits = 6;
  static const int _utf8Continuation = 0x80;
  static const int _utf8ContinuationMask = 0x3F;
  static const int _byteMask = 0xFF;

  static const String _formatError = 'FLAC keeps 16- or 24-bit samples of 1 to 8 channels';

  /// The FLAC file of [pcm].
  static Uint8List encode(PcmSamplesModel pcm) {
    final int channels = pcm.channels.length;
    if (!_sampleSizeCodes.containsKey(pcm.bitsPerSample) ||
        channels < 1 ||
        channels > _maxChannels ||
        pcm.sampleRate <= 0 ||
        pcm.sampleRate > _maxSampleRate) {
      throw const FormatException(_formatError);
    }
    final FlacBitWriter writer = FlacBitWriter()..bytes(FlacDecoder.magic.codeUnits);
    _writeStreamInfo(writer, pcm);
    int frame = 0;
    for (int start = 0; start < pcm.length; start += _blockSize) {
      final int size = math.min(_blockSize, pcm.length - start);
      _writeFrame(writer, pcm, frame++, start, size);
    }
    return writer.takeBytes();
  }

  static void _writeStreamInfo(FlacBitWriter writer, PcmSamplesModel pcm) {
    final int total = pcm.length;
    final int high = total ~/ FlacBits.powers[_totalLowBits];
    writer
      ..bits(1, 1)
      ..bits(0, _blockTypeBits)
      ..bits(_streamInfoLength, _blockLengthBits)
      ..bits(_blockSize, _blockSizeBits)
      ..bits(_blockSize, _blockSizeBits)
      ..bits(0, _frameSizeBits)
      ..bits(0, _frameSizeBits)
      ..bits(pcm.sampleRate, _sampleRateBits)
      ..bits(pcm.channels.length - 1, _channelBits)
      ..bits(pcm.bitsPerSample - 1, _sampleBits)
      ..bits(high, _totalHighBits)
      ..bits(total - high * FlacBits.powers[_totalLowBits], _totalLowBits)
      // No MD5: the app checks a file by decoding it.
      ..bytes(List<int>.filled(_md5Bytes, 0));
  }

  static void _writeFrame(FlacBitWriter writer, PcmSamplesModel pcm, int number, int start, int size) {
    final int bits = pcm.bitsPerSample;
    final List<Int32List> input = <Int32List>[
      for (final Int32List channel in pcm.channels) Int32List.sublistView(channel, start, start + size),
    ];
    int channelCode = input.length - 1;
    List<_Subframe> subframes;
    if (input.length == 2) {
      final Int32List left = input[0];
      final Int32List right = input[1];
      final Int32List mid = Int32List(size);
      final Int32List side = Int32List(size);
      for (int i = 0; i < size; i++) {
        mid[i] = (left[i] + right[i]) >> 1;
        side[i] = left[i] - right[i];
      }
      final _Subframe l = _Subframe.best(left, bits);
      final _Subframe r = _Subframe.best(right, bits);
      final _Subframe m = _Subframe.best(mid, bits);
      final _Subframe s = _Subframe.best(side, bits + 1);
      final List<(int, List<_Subframe>)> options = <(int, List<_Subframe>)>[
        (channelCode, <_Subframe>[l, r]),
        (_leftSide, <_Subframe>[l, s]),
        (_sideRight, <_Subframe>[s, r]),
        (_midSide, <_Subframe>[m, s]),
      ];
      (channelCode, subframes) = options.reduce(_smaller);
    } else {
      subframes = <_Subframe>[for (final Int32List channel in input) _Subframe.best(channel, bits)];
    }

    final int frameStart = writer.byteLength;
    final int sizeCode = size == _blockSize
        ? _blockSizeCode
        : (size <= _smallBlock ? _blockSize8BitCode : _blockSize16BitCode);
    writer
      ..bits(_frameSync, _syncBits)
      ..bits(sizeCode, _codeBits)
      ..bits(_rateCodes[pcm.sampleRate] ?? 0, _codeBits)
      ..bits(channelCode, _codeBits)
      ..bits(_sampleSizeCodes[bits]!, _sampleSizeBits)
      ..bits(0, 1);
    _writeUtf8(writer, number);
    if (sizeCode == _blockSize8BitCode) writer.bits(size - 1, _byteBits);
    if (sizeCode == _blockSize16BitCode) writer.bits(size - 1, _wordBits);
    writer.bits(FlacBits.crc8(writer.view(frameStart)), _byteBits);
    for (final _Subframe subframe in subframes) {
      subframe.write(writer);
    }
    writer
      ..align()
      ..bits(FlacBits.crc16(writer.view(frameStart)), _wordBits);
  }

  static (int, List<_Subframe>) _smaller((int, List<_Subframe>) a, (int, List<_Subframe>) b) =>
      a.$2.first.bits + a.$2.last.bits <= b.$2.first.bits + b.$2.last.bits ? a : b;

  /// Writes the frame [number] in the UTF-8 like code of FLAC.
  static void _writeUtf8(FlacBitWriter writer, int number) {
    if (number < _utf8OneByte) {
      writer.bits(number, _byteBits);
      return;
    }
    final List<int> continuation = <int>[];
    int rest = number;
    // A lead byte of n ones holds 7 - n bits of the number.
    int leadBits = _utf8ContinuationBits - 1;
    while (rest >= (1 << leadBits)) {
      continuation.insert(0, _utf8Continuation | (rest & _utf8ContinuationMask));
      rest >>>= _utf8ContinuationBits;
      leadBits--;
    }
    final int ones = continuation.length + 1;
    final int lead = (_byteMask << (_byteBits - ones)) & _byteMask;
    writer
      ..bits(lead | rest, _byteBits)
      ..bytes(continuation);
  }
}

/// One channel of a frame as it will be written, and how many bits it takes.
sealed class _Subframe {
  static const int _headerBits = 8;
  static const int _typeBits = 6;
  static const int _minLpcSize = 128;
  static const int _maxFixedOrder = 4;

  /// Low bits that are zero in every sample (a 16-bit take kept in 24 bits); they are not written.
  int wasted = 0;

  /// Bits of the subframe without its header.
  int get bodyBits;

  /// Bits of the subframe.
  int get bits => _headerBits + wasted + bodyBits;

  /// Writes the subframe after its header.
  void writeBody(FlacBitWriter writer);

  /// Writes the subframe of [type].
  void writeAs(FlacBitWriter writer, int type) {
    writer
      ..bits(0, 1)
      ..bits(type, _typeBits);
    if (wasted == 0) {
      writer.bits(0, 1);
    } else {
      writer
        ..bits(1, 1)
        ..unary(wasted - 1);
    }
    writeBody(writer);
  }

  /// Writes the subframe.
  void write(FlacBitWriter writer);

  /// The smallest subframe of [samples] of [bits] bits.
  static _Subframe best(Int32List samples, int bits) {
    final int first = samples.first;
    if (samples.every((int sample) => sample == first)) return _Constant(first, bits);
    int ored = 0;
    for (final int sample in samples) {
      ored |= sample;
    }
    int wasted = 0;
    while (ored & 1 == 0) {
      ored >>= 1;
      wasted++;
    }
    if (wasted == 0) return _bestOf(samples, bits);
    final int divisor = 1 << wasted;
    final Int32List shifted = Int32List(samples.length);
    for (int i = 0; i < samples.length; i++) {
      shifted[i] = samples[i] ~/ divisor;
    }
    return _bestOf(shifted, bits - wasted)..wasted = wasted;
  }

  static _Subframe _bestOf(Int32List samples, int bits) {
    final _Verbatim verbatim = _Verbatim(samples, bits);
    if (samples.length <= _maxFixedOrder) return verbatim;
    _Subframe best = verbatim;
    final _Predicted fixed = _Predicted.fixed(samples, bits);
    if (fixed.bits < best.bits) best = fixed;
    if (samples.length >= _minLpcSize) {
      final _Predicted? lpc = _Predicted.lpc(samples, bits);
      if (lpc != null && lpc.bits < best.bits) best = lpc;
    }
    return best;
  }
}

final class _Constant extends _Subframe {
  static const int _type = 0;

  final int value;
  final int sampleBits;

  _Constant(this.value, this.sampleBits);

  @override
  int get bodyBits => sampleBits;

  @override
  void write(FlacBitWriter writer) => writeAs(writer, _type);

  @override
  void writeBody(FlacBitWriter writer) => writer.signed(value, sampleBits);
}

final class _Verbatim extends _Subframe {
  static const int _type = 1;

  final Int32List samples;
  final int sampleBits;

  _Verbatim(this.samples, this.sampleBits);

  @override
  int get bodyBits => samples.length * sampleBits;

  @override
  void write(FlacBitWriter writer) => writeAs(writer, _type);

  @override
  void writeBody(FlacBitWriter writer) {
    for (final int sample in samples) {
      writer.signed(sample, sampleBits);
    }
  }
}

/// A subframe of a fixed or an LPC prediction: warm-up samples, the predictor and the Rice-coded residual.
final class _Predicted extends _Subframe {
  static const int _fixedType = 8;
  static const int _lpcType = 32;
  static const int _precisionBits = 4;
  static const int _shiftBits = 5;
  static const int _maxShift = 15;
  static const int _maxLpcOrder = 8;
  static const int _precision16 = 12;
  static const int _precisionWide = 15;
  static const int _narrowBits = 17;
  static const int _accumulatorBits = 32;
  static const int _residualLimit = 1 << 30;
  static const double _taper = 0.25;
  static const double _half = 0.5;
  static const int _fixed3 = 3;
  static const int _fixed4 = 4;
  static const int _fixed6 = 6;

  final Int32List samples;
  final int sampleBits;
  final int order;

  /// `null` for a fixed prediction.
  final Int32List? coefficients;
  final int precision;
  final int shift;
  final Int32List residual;
  final _RicePlan rice;

  _Predicted({
    required this.samples,
    required this.sampleBits,
    required this.order,
    required this.coefficients,
    required this.precision,
    required this.shift,
    required this.residual,
  }) : rice = _RicePlan.of(residual, order);

  @override
  int get bodyBits =>
      order * sampleBits + (coefficients == null ? 0 : _precisionBits + _shiftBits + order * precision) + rice.bits;

  @override
  void write(FlacBitWriter writer) => writeAs(writer, coefficients == null ? _fixedType + order : _lpcType + order - 1);

  @override
  void writeBody(FlacBitWriter writer) {
    final Int32List? lpc = coefficients;
    for (int i = 0; i < order; i++) {
      writer.signed(samples[i], sampleBits);
    }
    if (lpc != null) {
      writer
        ..bits(precision - 1, _precisionBits)
        ..signed(shift, _shiftBits);
      for (final int coefficient in lpc) {
        writer.signed(coefficient, precision);
      }
    }
    rice.write(writer, residual, order);
  }

  /// The fixed prediction whose residual is the smallest.
  static _Predicted fixed(Int32List x, int bits) {
    final List<int> totals = List<int>.filled(_fixed4 + 1, 0);
    for (int i = _fixed4; i < x.length; i++) {
      final int e0 = x[i];
      final int e1 = e0 - x[i - 1];
      final int e2 = e1 - (x[i - 1] - x[i - 2]);
      final int e3 = e2 - (x[i - 1] - 2 * x[i - 2] + x[i - _fixed3]);
      final int e4 = e3 - (x[i - 1] - _fixed3 * x[i - 2] + _fixed3 * x[i - _fixed3] - x[i - _fixed4]);
      totals[0] += e0.abs();
      totals[1] += e1.abs();
      totals[2] += e2.abs();
      totals[_fixed3] += e3.abs();
      totals[_fixed4] += e4.abs();
    }
    int order = 0;
    for (int candidate = 1; candidate <= _fixed4; candidate++) {
      if (totals[candidate] < totals[order]) order = candidate;
    }
    final Int32List residual = Int32List(x.length);
    for (int i = order; i < x.length; i++) {
      residual[i] =
          x[i] -
          switch (order) {
            0 => 0,
            1 => x[i - 1],
            2 => 2 * x[i - 1] - x[i - 2],
            _fixed3 => _fixed3 * (x[i - 1] - x[i - 2]) + x[i - _fixed3],
            _ => _fixed4 * (x[i - 1] + x[i - _fixed3]) - _fixed6 * x[i - 2] - x[i - _fixed4],
          };
    }
    return _Predicted(
      samples: x,
      sampleBits: bits,
      order: order,
      coefficients: null,
      precision: 0,
      shift: 0,
      residual: residual,
    );
  }

  /// The LPC prediction of the order that promises the fewest bits, or `null` when none fits the format.
  static _Predicted? lpc(Int32List x, int bits) {
    final int n = x.length;
    final int maxOrder = math.min(_maxLpcOrder, n - 1);
    // Autocorrelation of the samples under a Tukey window.
    final Float64List windowed = Float64List(n);
    final int taper = math.max(1, (n * _taper).floor());
    for (int i = 0; i < n; i++) {
      final int edge = math.min(i, n - 1 - i);
      final double weight = edge >= taper ? 1 : _half * (1 - math.cos(math.pi * edge / taper));
      windowed[i] = x[i] * weight;
    }
    final Float64List r = Float64List(maxOrder + 1);
    for (int lag = 0; lag <= maxOrder; lag++) {
      double sum = 0;
      for (int i = lag; i < n; i++) {
        sum += windowed[i] * windowed[i - lag];
      }
      r[lag] = sum;
    }
    if (r[0] <= 0) return null;

    // Levinson–Durbin: the predictor of every order and the error it leaves.
    final List<Float64List> predictors = <Float64List>[];
    final Float64List errors = Float64List(maxOrder + 1);
    Float64List current = Float64List(0);
    double error = r[0];
    for (int i = 0; i < maxOrder; i++) {
      double acc = r[i + 1];
      for (int j = 0; j < i; j++) {
        acc -= current[j] * r[i - j];
      }
      final double k = acc / error;
      final Float64List next = Float64List(i + 1);
      for (int j = 0; j < i; j++) {
        next[j] = current[j] - k * current[i - 1 - j];
      }
      next[i] = k;
      error *= 1 - k * k;
      if (!(error > 0)) break;
      current = next;
      predictors.add(next);
      errors[i + 1] = error;
    }
    if (predictors.isEmpty) return null;

    int bestOrder = 1;
    double bestBits = double.infinity;
    for (int order = 1; order <= predictors.length; order++) {
      final double perSample = math.max(0, _half * math.log(errors[order] / (2 * n)) / math.ln2);
      final double total = perSample * (n - order) + order * (_precisionOf(bits, order) + bits);
      if (total < bestBits) {
        bestBits = total;
        bestOrder = order;
      }
    }
    return _quantized(x, bits, predictors[bestOrder - 1]);
  }

  /// The predictor [lp] in whole numbers, with its residual; `null` when it does not fit the format.
  static _Predicted? _quantized(Int32List x, int bits, Float64List lp) {
    final int order = lp.length;
    final int precision = _precisionOf(bits, order);
    double largest = 0;
    for (final double c in lp) {
      largest = math.max(largest, c.abs());
    }
    if (!(largest > 0) || !largest.isFinite) return null;
    final int log2 = (math.log(largest) / math.ln2).floor();
    final int shift = math.min(_maxShift, precision - 2 - log2);
    if (shift < 0) return null;
    final int qMax = (1 << (precision - 1)) - 1;
    final int qMin = -(1 << (precision - 1));
    final Int32List coefficients = Int32List(order);
    double carried = 0;
    for (int i = 0; i < order; i++) {
      carried += lp[i] * (1 << shift);
      final int q = carried.round().clamp(qMin, qMax);
      carried -= q;
      coefficients[i] = q;
    }
    final int divisor = 1 << shift;
    final Int32List residual = Int32List(x.length);
    for (int i = order; i < x.length; i++) {
      int sum = 0;
      for (int j = 0; j < order; j++) {
        sum += coefficients[j] * x[i - 1 - j];
      }
      final int value = x[i] - FlacDecoder.floorDivide(sum, divisor);
      if (value >= _residualLimit || value <= -_residualLimit) return null;
      residual[i] = value;
    }
    return _Predicted(
      samples: x,
      sampleBits: bits,
      order: order,
      coefficients: coefficients,
      precision: precision,
      shift: shift,
      residual: residual,
    );
  }

  /// Bits of an LPC coefficient: as the reference encoder chooses them, so that the sum of a prediction fits in 32
  /// bits for 16-bit samples.
  static int _precisionOf(int bits, int order) =>
      bits <= _narrowBits ? math.min(_precision16, _accumulatorBits - bits - order.bitLength) : _precisionWide;
}

/// How a residual is split into partitions and the Rice parameter of each.
final class _RicePlan {
  static const int _methodBits = 2;
  static const int _partitionOrderBits = 4;
  static const int _parameterBits = 4;
  static const int _parameter2Bits = 5;
  static const int _maxParameter = 14;
  static const int _maxParameter2 = 30;
  static const int _maxPartitionOrder = 6;

  final int partitionOrder;
  final List<int> parameters;
  final int bits;

  _RicePlan(this.partitionOrder, this.parameters, this.bits);

  bool get _wide => parameters.any((int k) => k > _maxParameter);

  /// The partitions and parameters that need the fewest bits for [residual] after [order] warm-up samples.
  factory _RicePlan.of(Int32List residual, int order) {
    final int n = residual.length;
    int maxOrder = 0;
    while (maxOrder < _maxPartitionOrder && n % (1 << (maxOrder + 1)) == 0 && (n >> (maxOrder + 1)) > order) {
      maxOrder++;
    }
    // The sums of the folded residual in the smallest partitions, then merged in pairs.
    List<double> sums = List<double>.filled(1 << maxOrder, 0);
    final int smallest = n >> maxOrder;
    for (int i = order; i < n; i++) {
      final int value = residual[i];
      sums[i ~/ smallest] += value >= 0 ? value * 2 : -value * 2 - 1;
    }
    _RicePlan? best;
    for (int partitionOrder = maxOrder; partitionOrder >= 0; partitionOrder--) {
      final int partitions = 1 << partitionOrder;
      final int size = n >> partitionOrder;
      final List<int> parameters = <int>[];
      double total = 0;
      for (int p = 0; p < partitions; p++) {
        final int count = p == 0 ? size - order : size;
        final (int, double) chosen = _parameterOf(count, sums[p]);
        parameters.add(chosen.$1);
        total += chosen.$2;
      }
      final bool wide = parameters.any((int k) => k > _maxParameter);
      final int bits =
          _methodBits + _partitionOrderBits + partitions * (wide ? _parameter2Bits : _parameterBits) + total.ceil();
      if (best == null || bits < best.bits) best = _RicePlan(partitionOrder, parameters, bits);
      if (partitionOrder > 0) {
        sums = <double>[for (int p = 0; p < partitions; p += 2) sums[p] + sums[p + 1]];
      }
    }
    return best!;
  }

  /// The parameter of a partition of [count] folded values that add up to [sum], with the bits it needs.
  static (int, double) _parameterOf(int count, double sum) {
    if (count == 0) return (0, 0);
    final double mean = sum / count;
    final int guess = mean < 1 ? 0 : math.min(_maxParameter2, (math.log(mean) / math.ln2).floor());
    int bestK = guess;
    double bestBits = double.infinity;
    for (int k = math.max(0, guess - 1); k <= math.min(_maxParameter2, guess + 1); k++) {
      final double bits = count * (k + 1) + sum / (1 << k);
      if (bits < bestBits) {
        bestBits = bits;
        bestK = k;
      }
    }
    return (bestK, bestBits);
  }

  void write(FlacBitWriter writer, Int32List residual, int order) {
    final bool wide = _wide;
    final int parameterBits = wide ? _parameter2Bits : _parameterBits;
    writer
      ..bits(wide ? 1 : 0, _methodBits)
      ..bits(partitionOrder, _partitionOrderBits);
    final int size = residual.length >> partitionOrder;
    int at = order;
    for (int p = 0; p < parameters.length; p++) {
      final int k = parameters[p];
      writer.bits(k, parameterBits);
      final int end = (p + 1) * size;
      final int mask = k == 0 ? 0 : FlacBits.powers[k] - 1;
      for (; at < end; at++) {
        final int value = residual[at];
        final int folded = value >= 0 ? value * 2 : -value * 2 - 1;
        writer.unary(folded >>> k);
        if (k > 0) writer.bits(folded & mask, k);
      }
    }
  }
}
