import 'dart:typed_data';

/// The fonts of the songbook.
enum SongbookFont {
  /// The text of the contents and the details.
  regular,

  /// The titles.
  bold,

  /// The lyrics, fixed-width.
  mono,
}

/// The colors of the songbook, as 0xAARRGGBB.
enum SongbookTone {
  /// Most text.
  normal(0xFF000000),

  /// The details, the headers and the page numbers.
  quiet(0xFF6B7280),

  /// The chords.
  chord(0xFFC2410C),

  /// The links back to the contents.
  link(0xFF1D4ED8);

  /// The color as 0xAARRGGBB.
  final int argb;

  /// A tone of the color [argb].
  const SongbookTone(this.argb);
}

/// A part of a piece of text in one color.
final class SongbookPieceSpanModel {
  /// The text.
  final String text;

  /// Its color.
  final SongbookTone tone;

  /// Creates a [SongbookPieceSpanModel].
  const SongbookPieceSpanModel(this.text, this.tone);
}

/// A piece of text of the songbook: a title, a line of the contents, a line of lyrics.
final class SongbookPieceModel {
  /// Its font.
  final SongbookFont font;

  /// Its size in points.
  final double size;

  /// Whether it wraps; a line of a tab does not.
  final bool softWrap;

  /// The widest it may be, in points.
  final double maxWidth;

  /// Its parts.
  final List<SongbookPieceSpanModel> spans;

  /// Creates a [SongbookPieceModel].
  const SongbookPieceModel({
    required this.font,
    required this.size,
    required this.softWrap,
    required this.maxWidth,
    required this.spans,
  });

  /// All its text.
  String get text => spans.map((SongbookPieceSpanModel span) => span.text).join();
}

/// A piece of text drawn by the device into a picture, for the scripts the fonts of the PDF cannot draw.
final class SongbookPictureModel {
  /// The PNG.
  final Uint8List png;

  /// Its width on the page in points.
  final double width;

  /// Its height on the page in points.
  final double height;

  /// Creates a [SongbookPictureModel].
  const SongbookPictureModel({required this.png, required this.width, required this.height});
}
