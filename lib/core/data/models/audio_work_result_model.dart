import 'dart:typed_data';

/// The answer of the audio worker: a file, a report, or both.
final class AudioWorkResultModel {
  static const String _emptyJson = '{}';

  /// The file that was made, if any.
  final Uint8List? file;

  /// What the job reports as JSON text.
  final String report;

  /// Creates an [AudioWorkResultModel].
  const AudioWorkResultModel({this.file, this.report = _emptyJson});
}
