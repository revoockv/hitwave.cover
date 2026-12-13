import 'dart:io';
import 'dart:isolate';

import 'wav_to_mp3.dart';

/// Turns a WAV file into an MP3 file (192 kbit/s) with a pure-Dart encoder, in a background
/// isolate so the interface keeps moving. Works the same on every platform.
class Mp3EncoderService {
  static const String _partSuffix = '.part';
  static const String _wavSuffix = '.wav';
  static const String _mp3Suffix = '.mp3';

  /// Where the MP3 of the WAV file at [wavPath] is kept: beside it, `.mp3` for `.wav`.
  static String mp3PathOf(String wavPath) => '${wavPath.substring(0, wavPath.length - _wavSuffix.length)}$_mp3Suffix';

  /// Writes the MP3 of the WAV file at [wavPath] to [mp3Path].
  Future<void> encode({required String wavPath, required String mp3Path}) =>
      Isolate.run(() => _encode(wavPath, mp3Path));

  static Future<void> _encode(String wavPath, String mp3Path) async {
    final File temporary = File('$mp3Path$_partSuffix');
    await temporary.writeAsBytes(WavToMp3.convert(await File(wavPath).readAsBytes()), flush: true);
    await temporary.rename(mp3Path);
  }
}
