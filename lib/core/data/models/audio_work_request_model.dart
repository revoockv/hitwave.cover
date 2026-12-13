import 'dart:typed_data';

import 'audio_job.dart';

/// What the audio worker of the web version is asked to do: the [job], the WAV file and the arguments of the job.
final class AudioWorkRequestModel {
  /// JSON text of a job without arguments.
  static const String emptyJson = '{}';

  /// What to do.
  final AudioJob job;

  /// Content of the WAV file.
  final Uint8List wav;

  /// Arguments of the job as JSON text.
  final String arguments;

  /// Creates an [AudioWorkRequestModel].
  const AudioWorkRequestModel({required this.job, required this.wav, this.arguments = emptyJson});
}
