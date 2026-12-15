import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../../../../core/data/data_sources/take_audio_codec.dart';
import 'take_to_mono.dart';

/// Keeps the takes as FLAC: lossless and about half the size of WAV.
///
/// The recorder writes WAV; right after recording the take becomes FLAC, and mono on the way when its two channels
/// carry the same signal (a mono microphone fills both). The takes of the versions before 1.4 are converted the same
/// way, and a device with such a version gets WAV again. Every FLAC file is decoded once more and compared sample by
/// sample before it is written, so nothing of the take is lost. Runs in a background isolate.
class TakeFileService {
  static const String _partSuffix = '.part';

  /// Writes the take the recorder made at [recordedPath] (WAV) as FLAC at [flacPath]; the WAV stays.
  Future<void> finishTake({required String recordedPath, required String flacPath}) =>
      Isolate.run(() => _convert(recordedPath, flacPath, TakeToMono.finish));

  /// Writes the WAV take at [wavPath] as FLAC at [flacPath], sample by sample the same; the WAV stays.
  Future<void> toFlac({required String wavPath, required String flacPath}) =>
      Isolate.run(() => _convert(wavPath, flacPath, TakeAudioCodec.flacOf));

  /// Writes the FLAC take at [flacPath] as WAV at [wavPath], for a device with a version before 1.4; the FLAC stays.
  Future<void> toWav({required String flacPath, required String wavPath}) =>
      Isolate.run(() => _convert(flacPath, wavPath, TakeAudioCodec.wavOf));

  static Future<void> _convert(String from, String to, Uint8List Function(Uint8List file) convert) async {
    final Uint8List converted = convert(await File(from).readAsBytes());
    final File part = File('$to$_partSuffix');
    await part.writeAsBytes(converted, flush: true);
    await part.rename(to);
  }
}
