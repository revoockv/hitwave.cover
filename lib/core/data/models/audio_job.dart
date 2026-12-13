/// The long calculations on audio that run beside the page in the web version.
enum AudioJob {
  /// Makes a take with two equal channels mono.
  mono,

  /// Makes an MP3 of a WAV file.
  mp3,

  /// Measures a take.
  analyze,

  /// Enhances a take.
  enhance,
}
