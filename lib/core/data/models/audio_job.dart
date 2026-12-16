/// The long calculations on audio that run beside the page in the web version.
enum AudioJob {
  /// Finishes a recorded WAV take: mono when its two channels are equal, then FLAC.
  take,

  /// Makes a FLAC file of a WAV take.
  flac,

  /// Makes an MP3 of a take.
  mp3,

  /// Measures a take.
  analyze,

  /// Enhances a take.
  enhance,
}
