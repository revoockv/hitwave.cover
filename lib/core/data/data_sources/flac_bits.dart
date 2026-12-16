import 'dart:typed_data';

/// Writes a FLAC stream bit by bit, the most significant bit first.
///
/// Every value written is below 2^32 and every bit operation stays within 32 bits, so it works the same in the web
/// version, where bit operations are 32-bit.
final class FlacBitWriter {
  static const int _bitsPerByte = 8;
  static const int _byteMask = 0xFF;
  static const int _initialBytes = 1 << 16;

  Uint8List _buffer = Uint8List(_initialBytes);
  int _length = 0;
  int _current = 0;
  int _filled = 0;

  /// Bytes written completely.
  int get byteLength => _length;

  /// Whether the next bit starts a byte.
  bool get isAligned => _filled == 0;

  /// Writes the lowest [count] bits of [value] (0 ≤ [value] < 2^32, [count] ≤ 32).
  void bits(int value, int count) {
    int left = count;
    while (left > 0) {
      final int free = _bitsPerByte - _filled;
      final int take = left < free ? left : free;
      left -= take;
      final int chunk = (value >>> left) & ((1 << take) - 1);
      _current = (_current << take) | chunk;
      _filled += take;
      if (_filled == _bitsPerByte) _flush();
    }
  }

  /// Writes [value] as a two's complement number of [count] bits ([count] ≤ 32).
  void signed(int value, int count) => bits(value < 0 ? value + _powers[count] : value, count);

  /// Writes [count] zero bits and a one: the unary code of [count].
  void unary(int count) {
    int left = count;
    while (left > 0) {
      final int free = _bitsPerByte - _filled;
      final int take = left < free ? left : free;
      left -= take;
      _current <<= take;
      _filled += take;
      if (_filled == _bitsPerByte) _flush();
    }
    bits(1, 1);
  }

  /// Writes zero bits up to the next byte.
  void align() {
    if (_filled > 0) bits(0, _bitsPerByte - _filled);
  }

  /// Writes whole [bytes]; the writer must be aligned.
  void bytes(List<int> bytes) {
    for (final int byte in bytes) {
      bits(byte, _bitsPerByte);
    }
  }

  /// The bytes written so far, from [start] up to [end] (the end by default).
  Uint8List view(int start, [int? end]) => Uint8List.sublistView(_buffer, start, end ?? _length);

  /// Everything written; the writer must be aligned.
  Uint8List takeBytes() => Uint8List.fromList(Uint8List.sublistView(_buffer, 0, _length));

  void _flush() {
    if (_length == _buffer.length) {
      final Uint8List bigger = Uint8List(_buffer.length * 2)..setRange(0, _length, _buffer);
      _buffer = bigger;
    }
    _buffer[_length++] = _current & _byteMask;
    _current = 0;
    _filled = 0;
  }

  /// 2^n for n in 0…33, made by multiplication, which is exact in the web version too.
  static final List<int> _powers = FlacBits.powers;
}

/// Reads a FLAC stream bit by bit, the most significant bit first; throws a [FormatException] past its end.
final class FlacBitReader {
  static const int _bitsPerByte = 8;
  static const int _byteMask = 0xFF;
  static const int _offsetMask = 7;
  static const int _byteShift = 3;
  static const String _endError = 'The FLAC stream ends too early';

  final Uint8List _bytes;
  int _position = 0;

  /// Creates a reader of [_bytes] from [start] (in bytes).
  FlacBitReader(this._bytes, {int start = 0}) : _position = start * _bitsPerByte;

  /// The byte the next bit is in.
  int get byteOffset => _position >>> _byteShift;

  /// Whether the next bit starts a byte.
  bool get isAligned => _position & _offsetMask == 0;

  /// Whether every byte was read.
  bool get isAtEnd => byteOffset >= _bytes.length;

  /// Reads [count] bits (≤ 32) as a number without sign.
  int bits(int count) {
    int result = 0;
    int left = count;
    while (left > 0) {
      final int index = _position >>> _byteShift;
      if (index >= _bytes.length) throw const FormatException(_endError);
      final int available = _bitsPerByte - (_position & _offsetMask);
      final int take = left < available ? left : available;
      final int chunk = (_bytes[index] >>> (available - take)) & ((1 << take) - 1);
      result = result * (1 << take) + chunk;
      left -= take;
      _position += take;
    }
    return result;
  }

  /// Reads a two's complement number of [count] bits (≤ 32).
  int signed(int count) {
    if (count == 0) return 0;
    final int value = bits(count);
    return value >= _powers[count - 1] ? value - _powers[count] : value;
  }

  /// Reads a unary code: the zero bits before the next one.
  int unary() {
    int count = 0;
    while (true) {
      final int index = _position >>> _byteShift;
      if (index >= _bytes.length) throw const FormatException(_endError);
      final int offset = _position & _offsetMask;
      final int rest = _bytes[index] & (_byteMask >>> offset);
      if (rest == 0) {
        count += _bitsPerByte - offset;
        _position += _bitsPerByte - offset;
        continue;
      }
      final int zeros = _leadingZeros[rest] - offset;
      count += zeros;
      _position += zeros + 1;
      return count;
    }
  }

  /// Skips the bits up to the next byte.
  void align() => _position = (_position + _offsetMask) & ~_offsetMask;

  /// Skips [count] whole bytes; the reader must be aligned.
  void skipBytes(int count) => _position += count * _bitsPerByte;

  /// Leading zero bits of every byte value.
  static final List<int> _leadingZeros = <int>[for (int byte = 0; byte <= _byteMask; byte++) _countLeadingZeros(byte)];

  static int _countLeadingZeros(int byte) {
    int zeros = 0;
    for (int bit = _bitsPerByte - 1; bit >= 0 && byte & (1 << bit) == 0; bit--) {
      zeros++;
    }
    return zeros;
  }

  static final List<int> _powers = FlacBits.powers;
}

/// What the writer and the reader share: the powers of two and the checksums of FLAC.
abstract final class FlacBits {
  static const int _powerCount = 34;
  static const int _crc8Polynomial = 0x07;
  static const int _crc16Polynomial = 0x8005;
  static const int _byteMask = 0xFF;
  static const int _wordMask = 0xFFFF;
  static const int _bitsPerByte = 8;
  static const int _crc8Top = 0x80;
  static const int _crc16Top = 0x8000;
  static const int _tableSize = 256;

  /// 2^n for n in 0…33, made by multiplication, which is exact in the web version too.
  static final List<int> powers = _makePowers();

  static final List<int> _crc8Table = <int>[for (int byte = 0; byte < _tableSize; byte++) _crc8Of(byte)];

  static final List<int> _crc16Table = <int>[for (int byte = 0; byte < _tableSize; byte++) _crc16Of(byte)];

  /// CRC-8 of a frame header (polynomial x^8 + x^2 + x + 1).
  static int crc8(Uint8List bytes) {
    int crc = 0;
    for (final int byte in bytes) {
      crc = _crc8Table[crc ^ byte];
    }
    return crc;
  }

  /// CRC-16 of a frame (polynomial x^16 + x^15 + x^2 + 1).
  static int crc16(Uint8List bytes) {
    int crc = 0;
    for (final int byte in bytes) {
      crc = ((crc << _bitsPerByte) & _wordMask) ^ _crc16Table[(crc >>> _bitsPerByte) ^ byte];
    }
    return crc;
  }

  static List<int> _makePowers() {
    final List<int> result = <int>[1];
    while (result.length < _powerCount) {
      result.add(result.last * 2);
    }
    return result;
  }

  static int _crc8Of(int byte) {
    int crc = byte;
    for (int bit = 0; bit < _bitsPerByte; bit++) {
      crc = crc & _crc8Top != 0 ? ((crc << 1) ^ _crc8Polynomial) & _byteMask : (crc << 1) & _byteMask;
    }
    return crc;
  }

  static int _crc16Of(int byte) {
    int crc = byte << _bitsPerByte;
    for (int bit = 0; bit < _bitsPerByte; bit++) {
      crc = crc & _crc16Top != 0 ? ((crc << 1) ^ _crc16Polynomial) & _wordMask : (crc << 1) & _wordMask;
    }
    return crc;
  }
}
