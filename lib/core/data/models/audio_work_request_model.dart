import 'dart:typed_data';

import 'audio_job.dart';

/// What the audio worker of the web version is asked to do: the [job], the take file and the arguments of the job.
final class AudioWorkRequestModel {
  /// JSON text of a job without arguments.
  static const String emptyJson = '{}';

  /// What to do.
  final AudioJob job;

  /// Content of the take file (FLAC or WAV).
  final Uint8List file;

  /// Arguments of the job as JSON text.
  final String arguments;

  /// Creates an [AudioWorkRequestModel].
  const AudioWorkRequestModel({required this.job, required this.file, this.arguments = emptyJson});
}
