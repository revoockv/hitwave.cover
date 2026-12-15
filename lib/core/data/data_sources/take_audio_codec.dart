import 'dart:typed_data';

import '../models/pcm_samples_model.dart';
import 'flac_decoder.dart';
import 'flac_encoder.dart';

/// The formats a take is kept in: FLAC since version 1.4 (lossless, about half the size), WAV before; both are read
/// everywhere.
///
/// Only calculates, so it runs in an isolate and in the audio worker of the web version.
abstract final class TakeAudioCodec {
  /// Extension of a FLAC take.
  static const String flacExtension = '.flac';

  /// Extension of a WAV take.
  static const String wavExtension = '.wav';

  static const String _dot = '.';
  static const String _separator = '/';
  static const String _checkError = 'The FLAC file does not give back the same samples';

  /// Whether the take [file] is FLAC.
  static bool isFlac(Uint8List file) => FlacDecoder.isFlac(file);

  /// The take [file] as WAV: a FLAC file decoded, a WAV file as it is.
  static Uint8List wavOf(Uint8List file) => isFlac(file) ? FlacDecoder.decode(file).toWav() : file;

  /// The take [file] as FLAC: a 16- or 24-bit WAV file encoded and decoded once more to check that every sample comes
  /// back the same, a FLAC file as it is. Throws a [FormatException] for a WAV that FLAC cannot keep exactly.
  static Uint8List flacOf(Uint8List file) {
    if (isFlac(file)) return file;
    final PcmSamplesModel pcm = PcmSamplesModel.fromWav(file);
    final Uint8List flac = FlacEncoder.encode(pcm);
    if (!FlacDecoder.decode(flac).sameAs(pcm)) throw const FormatException(_checkError);
    return flac;
  }

  /// Whether [path] names a FLAC take.
  static bool isFlacPath(String path) => path.toLowerCase().endsWith(flacExtension);

  /// [path] without the extension of its file name.
  static String withoutExtension(String path) {
    final int dot = path.lastIndexOf(_dot);
    final int slash = path.lastIndexOf(_separator);
    return dot > slash ? path.substring(0, dot) : path;
  }
}
