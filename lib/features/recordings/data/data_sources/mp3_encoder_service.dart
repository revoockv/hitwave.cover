import 'dart:io';
import 'dart:isolate';

import '../../../../core/data/data_sources/take_audio_codec.dart';
import 'wav_to_mp3.dart';

/// Turns a take (FLAC or WAV) into an MP3 file (192 kbit/s) with a pure-Dart encoder, in a background
/// isolate so the interface keeps moving. Works the same on every platform.
class Mp3EncoderService {
  static const String _partSuffix = '.part';
  static const String _mp3Suffix = '.mp3';

  /// Where the MP3 of the take at [takePath] is kept: beside it, `.mp3` for `.flac` or `.wav`, so a take converted
  /// from WAV to FLAC keeps its MP3.
  static String mp3PathOf(String takePath) => '${TakeAudioCodec.withoutExtension(takePath)}$_mp3Suffix';

  /// Writes the MP3 of the take at [takePath] to [mp3Path].
  Future<void> encode({required String takePath, required String mp3Path}) =>
      Isolate.run(() => _encode(takePath, mp3Path));

  static Future<void> _encode(String takePath, String mp3Path) async {
    final File temporary = File('$mp3Path$_partSuffix');
    await temporary.writeAsBytes(WavToMp3.convert(await File(takePath).readAsBytes()), flush: true);
    await temporary.rename(mp3Path);
  }
}
