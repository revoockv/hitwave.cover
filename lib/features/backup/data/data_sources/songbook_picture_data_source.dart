import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../models/songbook_piece_model.dart';

/// Draws a piece of the songbook with the text engine of the device, which shapes every script (Arabic, Devanagari,
/// Thai…) and takes the glyphs the app's fonts lack from the fonts of the system. The PDF fonts cannot.
final class SongbookPictureDataSource {
  /// Pixels per point: about 290 dots per inch, sharp in print.
  static const double _scale = 4;
  static const String _monoFamily = 'RobotoMono';
  static const String _noPicture = 'The picture of a songbook line could not be made';

  /// Room between the lines of a wrapped piece, in parts of its size (as in the PDF).
  static const double _lineHeight = 1.25;

  /// Creates a [SongbookPictureDataSource].
  const SongbookPictureDataSource();

  /// [piece] as a PNG; a piece that does not wrap and is too wide is made smaller to fit.
  Future<SongbookPictureModel> draw(SongbookPieceModel piece) async {
    final TextPainter painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        style: TextStyle(
          fontFamily: piece.font == SongbookFont.mono ? _monoFamily : null,
          fontWeight: piece.font == SongbookFont.bold ? FontWeight.bold : FontWeight.normal,
          fontSize: piece.size * _scale,
          height: _lineHeight,
        ),
        children: <InlineSpan>[
          for (final SongbookPieceSpanModel span in piece.spans)
            TextSpan(
              text: span.text,
              style: TextStyle(color: Color(span.tone.argb)),
            ),
        ],
      ),
    )..layout(maxWidth: piece.softWrap ? piece.maxWidth * _scale : double.infinity);
    final int width = math.max(1, painter.width.ceil());
    final int height = math.max(1, painter.height.ceil());
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), Offset.zero);
    painter.dispose();
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(width, height);
    picture.dispose();
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png == null) throw StateError(_noPicture);
    final double pageWidth = width / _scale;
    final double shrink = pageWidth > piece.maxWidth ? piece.maxWidth / pageWidth : 1;
    return SongbookPictureModel(
      png: png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
      width: pageWidth * shrink,
      height: height / _scale * shrink,
    );
  }
}
