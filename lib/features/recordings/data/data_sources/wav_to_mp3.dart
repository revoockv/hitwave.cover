import 'dart:typed_data';

import 'package:glint_audio_pure/glint_audio_pure.dart';

import '../models/wav_pcm_model.dart';

/// Makes an MP3 (192 kbit/s) of a WAV with a pure-Dart encoder. Only calculates, so it runs in an isolate and in the
/// audio worker of the web version.
abstract final class WavToMp3 {
  static const int _bitrate = 192;
  static const String _rateError = 'MP3 does not support the sample rate ';
  static const String _hertz = ' Hz';

  /// The MP3 file of the WAV file [wavFile].
  static Uint8List convert(Uint8List wavFile) {
    final WavPcmModel wav = WavPcmModel.fromBytes(wavFile);
    if (!kMp3SampleRates.contains(wav.sampleRate)) {
      throw FormatException('$_rateError${wav.sampleRate}$_hertz');
    }
    return wav.channels.length == 1
        ? mp3EncodeMono(wav.channels.first, sampleRate: wav.sampleRate, bitrate: _bitrate)
        : mp3EncodeJointStereo(wav.channels[0], wav.channels[1], sampleRate: wav.sampleRate, bitrate: _bitrate);
  }
}
