/// Names of the fields and the kinds of messages between the page and the audio worker.
abstract final class AudioWorkerMessage {
  /// Number of the request a message belongs to.
  static const String id = 'id';

  /// Name of the job.
  static const String job = 'job';

  /// The WAV file of a request, or the file of an answer.
  static const String bytes = 'bytes';

  /// The arguments, the progress or the report as JSON text, or the text of the error.
  static const String text = 'text';

  /// Kind of an answer: one of the values below.
  static const String kind = 'kind';

  /// The worker runs and takes requests.
  static const String ready = 'ready';

  /// A step of the work started.
  static const String progress = 'progress';

  /// The work is done.
  static const String done = 'done';

  /// The work failed.
  static const String failed = 'failed';
}
