import 'dart:typed_data';

/// The samples of a take as whole numbers, exactly as a 16- or 24-bit WAV file or a FLAC file holds them: one list
/// per channel.
///
/// Only calculates and imports nothing of Flutter, so it runs in an isolate and in the audio worker of the web
/// version. Bit operations stay within 32 bits, which the web version needs.
final class PcmSamplesModel {
  static const String _riff = 'RIFF';
  static const String _wave = 'WAVE';
  static const String _formatChunk = 'fmt ';
  static const String _dataChunk = 'data';
  static const int _pcm = 1;
  static const int _extensible = 0xFFFE;
  static const int _headerSize = 12;
  static const int _chunkHeaderSize = 8;
  static const int _idSize = 4;
  static const int _bitsPerByte = 8;
  static const int _subFormatOffset = 24;
  static const int _bitsOffset = 14;
  static const int _sampleRateOffset = 4;
  static const int _bytes16 = 2;
  static const int _byteMask = 0xFF;
  static const int _sign24 = 0x800000;
  static const int _wrap24 = 0x1000000;

  // The header of a written file: RIFF/WAVE, a 16-byte `fmt ` chunk and the `data` chunk.
  static const int _writtenHeaderSize = 44;
  static const int _riffSizeAt = 4;
  static const int _waveAt = 8;
  static const int _formatAt = 12;
  static const int _formatSizeAt = 16;
  static const int _formatSize = 16;
  static const int _audioFormatAt = 20;
  static const int _channelsAt = 22;
  static const int _sampleRateAt = 24;
  static const int _byteRateAt = 28;
  static const int _blockAlignAt = 32;
  static const int _bitsAt = 34;
  static const int _dataAt = 36;
  static const int _dataSizeAt = 40;

  /// The sample sizes a take is kept with.
  static const Set<int> supportedBits = <int>{16, 24};

  static const String _notWavError = 'Not a WAV file';
  static const String _formatError = 'Only 16- and 24-bit PCM is kept exactly';

  /// Samples per second.
  final int sampleRate;

  /// Bits of one sample: 16 or 24.
  final int bitsPerSample;

  /// The samples of every channel, all of the same length.
  final List<Int32List> channels;

  /// Creates a [PcmSamplesModel].
  const PcmSamplesModel({required this.sampleRate, required this.bitsPerSample, required this.channels});

  /// Samples of one channel.
  int get length => channels.isEmpty ? 0 : channels.first.length;

  /// Reads a 16- or 24-bit PCM WAV file; throws a [FormatException] for anything else (a float WAV cannot be kept
  /// exactly as whole numbers).
  factory PcmSamplesModel.fromWav(Uint8List bytes) {
    final ByteData data = ByteData.sublistView(bytes);
    if (bytes.length < _headerSize || _id(bytes, 0) != _riff || _id(bytes, _idSize * 2) != _wave) {
      throw const FormatException(_notWavError);
    }
    int format = 0;
    int channelCount = 0;
    int sampleRate = 0;
    int bits = 0;
    int position = _headerSize;
    while (position + _chunkHeaderSize <= bytes.length) {
      final String id = _id(bytes, position);
      final int size = data.getUint32(position + _idSize, Endian.little);
      final int body = position + _chunkHeaderSize;
      if (id == _formatChunk) {
        format = data.getUint16(body, Endian.little);
        channelCount = data.getUint16(body + 2, Endian.little);
        sampleRate = data.getUint32(body + _sampleRateOffset, Endian.little);
        bits = data.getUint16(body + _bitsOffset, Endian.little);
        if (format == _extensible && size >= _subFormatOffset + 2) {
          format = data.getUint16(body + _subFormatOffset, Endian.little);
        }
      } else if (id == _dataChunk) {
        if (format != _pcm || !supportedBits.contains(bits) || channelCount < 1 || sampleRate <= 0) {
          throw const FormatException(_formatError);
        }
        final int width = bits ~/ _bitsPerByte;
        final int end = body + size <= bytes.length ? body + size : bytes.length;
        final int frames = (end - body) ~/ (width * channelCount);
        final List<Int32List> channels = <Int32List>[
          for (int channel = 0; channel < channelCount; channel++) Int32List(frames),
        ];
        int at = body;
        for (int frame = 0; frame < frames; frame++) {
          for (int channel = 0; channel < channelCount; channel++) {
            channels[channel][frame] = width == _bytes16 ? data.getInt16(at, Endian.little) : _int24(bytes, at);
            at += width;
          }
        }
        return PcmSamplesModel(sampleRate: sampleRate, bitsPerSample: bits, channels: channels);
      }
      position = body + size + (size & 1);
    }
    throw const FormatException(_notWavError);
  }

  /// This take as a PCM WAV file of [bitsPerSample] bits.
  Uint8List toWav() {
    final int width = bitsPerSample ~/ _bitsPerByte;
    final int frames = length;
    final int blockAlign = width * channels.length;
    final int dataSize = frames * blockAlign;
    final Uint8List bytes = Uint8List(_writtenHeaderSize + dataSize);
    final ByteData data = ByteData.sublistView(bytes);
    void id(int at, String text) {
      for (int i = 0; i < text.length; i++) {
        bytes[at + i] = text.codeUnitAt(i);
      }
    }

    id(0, _riff);
    data.setUint32(_riffSizeAt, _writtenHeaderSize - _chunkHeaderSize + dataSize, Endian.little);
    id(_waveAt, _wave);
    id(_formatAt, _formatChunk);
    data.setUint32(_formatSizeAt, _formatSize, Endian.little);
    data.setUint16(_audioFormatAt, _pcm, Endian.little);
    data.setUint16(_channelsAt, channels.length, Endian.little);
    data.setUint32(_sampleRateAt, sampleRate, Endian.little);
    data.setUint32(_byteRateAt, sampleRate * blockAlign, Endian.little);
    data.setUint16(_blockAlignAt, blockAlign, Endian.little);
    data.setUint16(_bitsAt, bitsPerSample, Endian.little);
    id(_dataAt, _dataChunk);
    data.setUint32(_dataSizeAt, dataSize, Endian.little);
    int at = _writtenHeaderSize;
    for (int frame = 0; frame < frames; frame++) {
      for (final Int32List channel in channels) {
        final int value = channel[frame];
        if (width == _bytes16) {
          data.setInt16(at, value, Endian.little);
        } else {
          final int unsigned = value < 0 ? value + _wrap24 : value;
          bytes[at] = unsigned & _byteMask;
          bytes[at + 1] = (unsigned >> _bitsPerByte) & _byteMask;
          bytes[at + 2] = (unsigned >> (_bitsPerByte * 2)) & _byteMask;
        }
        at += width;
      }
    }
    return bytes;
  }

  /// Whether [other] holds exactly the same samples.
  bool sameAs(PcmSamplesModel other) {
    if (other.sampleRate != sampleRate ||
        other.bitsPerSample != bitsPerSample ||
        other.channels.length != channels.length ||
        other.length != length) {
      return false;
    }
    for (int channel = 0; channel < channels.length; channel++) {
      final Int32List mine = channels[channel];
      final Int32List theirs = other.channels[channel];
      for (int i = 0; i < mine.length; i++) {
        if (mine[i] != theirs[i]) return false;
      }
    }
    return true;
  }

  static int _int24(Uint8List bytes, int at) {
    final int value = bytes[at] | bytes[at + 1] << _bitsPerByte | bytes[at + 2] << (_bitsPerByte * 2);
    return value & _sign24 != 0 ? value - _wrap24 : value;
  }

  static String _id(Uint8List bytes, int at) => String.fromCharCodes(bytes, at, at + _idSize);
}
