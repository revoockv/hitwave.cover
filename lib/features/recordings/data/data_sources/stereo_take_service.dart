import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'take_to_mono.dart';

/// Keeps a stereo take only when it really is stereo.
///
/// The recorder asks for two channels, so devices with a stereo microphone record stereo. On a
/// mono microphone the platform fills both channels with the same signal; such a take is
/// rewritten as mono, which halves the file and changes nothing audible. Runs in a background
/// isolate.
class StereoTakeService {
  static const String _partSuffix = '.part';

  /// Rewrites the WAV file at [path] as 16-bit mono when its two channels carry the same
  /// signal; returns whether it did. Mono and real stereo files stay as they are.
  Future<bool> collapseFakeStereo(String path) => Isolate.run(() => _collapse(path));

  static Future<bool> _collapse(String path) async {
    final File file = File(path);
    final Uint8List? mono = TakeToMono.convert(await file.readAsBytes());
    if (mono == null) return false;
    final File part = File('$path$_partSuffix');
    await part.writeAsBytes(mono, flush: true);
    await part.rename(path);
    return true;
  }
}
