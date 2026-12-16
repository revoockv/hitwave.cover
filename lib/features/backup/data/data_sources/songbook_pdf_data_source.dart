import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/songbook_labels.dart';
import '../models/songbook_song_model.dart';

/// Makes the songbook PDF: a first page with the title and the contents, whose lines link to the songs, then every
/// song from a new page, its lyrics in a fixed-width font so the chords stay over their words and the tabs keep their
/// columns. Each song is a bookmark too, and every song page links back to the contents.
///
/// The work runs in an isolate where there is one (not in a browser).
final class SongbookPdfDataSource {
  static const String _regularFont = 'assets/fonts/Roboto-Regular.ttf';
  static const String _boldFont = 'assets/fonts/Roboto-Bold.ttf';
  static const String _monoFont = 'assets/fonts/RobotoMono-Regular.ttf';

  /// Creates a [SongbookPdfDataSource].
  const SongbookPdfDataSource();

  /// The PDF of [songs], in this order, with [labels].
  Future<Uint8List> make({required List<SongbookSongModel> songs, required SongbookLabels labels}) async {
    final SongbookJob job = SongbookJob(
      songs: songs,
      labels: labels,
      regular: await rootBundle.load(_regularFont),
      bold: await rootBundle.load(_boldFont),
      mono: await rootBundle.load(_monoFont),
    );
    return compute(SongbookPdf.build, job);
  }
}

/// Everything [SongbookPdf.build] needs, sent to the isolate.
final class SongbookJob {
  /// The songs in the order of the book.
  final List<SongbookSongModel> songs;

  /// The words printed in the book.
  final SongbookLabels labels;

  /// The font of the headings and the contents.
  final ByteData regular;

  /// The bold font of the titles.
  final ByteData bold;

  /// The fixed-width font of the lyrics.
  final ByteData mono;

  /// Creates a [SongbookJob].
  const SongbookJob({
    required this.songs,
    required this.labels,
    required this.regular,
    required this.bold,
    required this.mono,
  });
}

/// The layout of the songbook.
abstract final class SongbookPdf {
  static const double _margin = 40;
  static const double _titleSize = 26;
  static const double _songTitleSize = 18;
  static const double _headingSize = 14;

  /// Size of the text of the contents and the details.
  static const double textSize = 11;

  /// Size of the headers and the page numbers.
  static const double smallSize = 9;
  static const double _maxLyricsSize = 10.5;
  static const double _minLyricsSize = 6;

  /// The smallest size a tab line shrinks to.
  static const double minTabSize = 4;

  /// Width of a character of the fixed-width font, in parts of its size (a little more than RobotoMono's 0.6).
  static const double monoAdvance = 0.61;

  /// Room between the lines of lyrics, in parts of their size.
  static const double lineSpacing = 0.25;
  static const double _gapTiny = 4;
  static const double _gapSmall = 8;
  static const double _gapLarge = 20;

  /// Room above and under a line of the contents.
  static const double contentsRowGap = 3;

  /// Width of the page numbers of the contents.
  static const double pageNumberWidth = 40;

  /// The contents and every song can take this many pages at most.
  static const int _maxPages = 1000;
  static const String _contentsAnchor = 'contents';
  static const String _songAnchor = 'song-';

  /// Between the parts of a line of details.
  static const String detailsSeparator = ' · ';
  static const String _creator = 'Hitwave Cover';

  /// Color of the chords.
  static const PdfColor chordColor = PdfColor.fromInt(0xFFC2410C);

  /// Color of the details.
  static const PdfColor quietColor = PdfColor.fromInt(0xFF6B7280);
  static const PdfColor _linkColor = PdfColor.fromInt(0xFF1D4ED8);

  /// The PDF of [job]. The book is laid out twice: first to learn the page every song starts on, then with those
  /// numbers in the contents (they take the same room, so nothing moves).
  static Future<Uint8List> build(SongbookJob job) {
    final _Fonts fonts = _Fonts.of(job);
    return _layout(job, fonts, _layout(job, fonts, null).firstPages).document.save();
  }

  /// The page every song of [job] starts on, counted from 1 (the contents come first).
  static List<int> firstPagesOf(SongbookJob job) => _layout(job, _Fonts.of(job), null).firstPages;

  static ({pw.Document document, List<int> firstPages}) _layout(SongbookJob job, _Fonts fonts, List<int>? pages) {
    final pw.Document document = pw.Document(
      title: job.labels.title,
      creator: _creator,
      theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold, fontFallback: <pw.Font>[fonts.mono]),
    );
    document.addPage(_contents(job, fonts, pages));
    final List<int> firstPages = <int>[];
    for (int index = 0; index < job.songs.length; index++) {
      firstPages.add(document.document.pdfPageList.pages.length + 1);
      document.addPage(_song(index, job.songs[index], job.labels, fonts));
    }
    return (document: document, firstPages: firstPages);
  }

  static pw.MultiPage _contents(SongbookJob job, _Fonts fonts, List<int>? pages) => pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_margin),
    maxPages: _maxPages,
    footer: _PageNumber.new,
    build: (pw.Context context) => <pw.Widget>[
      pw.Text(
        job.labels.title,
        style: pw.TextStyle(font: fonts.bold, fontSize: _titleSize),
      ),
      pw.SizedBox(height: _gapTiny),
      pw.Text(
        job.labels.subtitle,
        style: const pw.TextStyle(fontSize: textSize, color: quietColor),
      ),
      pw.SizedBox(height: _gapLarge),
      pw.Outline(
        name: _contentsAnchor,
        title: job.labels.contents,
        child: pw.Text(
          job.labels.contents,
          style: pw.TextStyle(font: fonts.bold, fontSize: _headingSize),
        ),
      ),
      pw.SizedBox(height: _gapSmall),
      for (int index = 0; index < job.songs.length; index++)
        _ContentsRow(
          anchor: '$_songAnchor$index',
          song: job.songs[index],
          page: pages == null ? '' : '${pages[index]}',
        ),
    ],
  );

  static pw.MultiPage _song(int index, SongbookSongModel song, SongbookLabels labels, _Fonts fonts) {
    final double contentWidth = PdfPageFormat.a4.width - 2 * _margin;
    final double size = song.width == 0
        ? _maxLyricsSize
        : (contentWidth / (song.width * monoAdvance)).clamp(_minLyricsSize, _maxLyricsSize);
    final String details = <String>[
      song.author,
      ?song.album,
    ].where((String part) => part.isNotEmpty).join(detailsSeparator);
    int? firstPage;
    return pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(_margin),
      maxPages: _maxPages,
      header: (pw.Context context) {
        firstPage ??= context.pageNumber;
        return pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: _gapSmall),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: <pw.Widget>[
              pw.Text(
                context.pageNumber == firstPage ? '' : song.title,
                style: const pw.TextStyle(fontSize: smallSize, color: quietColor),
              ),
              pw.Link(
                destination: _contentsAnchor,
                child: pw.Text(
                  labels.contents,
                  style: const pw.TextStyle(fontSize: smallSize, color: _linkColor),
                ),
              ),
            ],
          ),
        );
      },
      footer: _PageNumber.new,
      build: (pw.Context context) => <pw.Widget>[
        pw.Outline(
          name: '$_songAnchor$index',
          title: song.title,
          child: pw.Text(
            song.name,
            style: pw.TextStyle(font: fonts.bold, fontSize: _songTitleSize),
          ),
        ),
        if (details.isNotEmpty) ...<pw.Widget>[
          pw.SizedBox(height: _gapTiny),
          pw.Text(
            details,
            style: const pw.TextStyle(fontSize: textSize, color: quietColor),
          ),
        ],
        pw.SizedBox(height: _gapLarge),
        for (final SongbookLineModel line in song.lines)
          _LyricsLine(line: line, size: size, contentWidth: contentWidth, fonts: fonts),
      ],
    );
  }
}

/// The fonts of the book.
final class _Fonts {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font mono;

  const _Fonts({required this.regular, required this.bold, required this.mono});

  _Fonts.of(SongbookJob job)
    : regular = pw.Font.ttf(job.regular),
      bold = pw.Font.ttf(job.bold),
      mono = pw.Font.ttf(job.mono);
}

/// A line of the contents: the name and the author of a song, linked to it, and the page it starts on.
final class _ContentsRow extends pw.StatelessWidget {
  final String anchor;
  final SongbookSongModel song;
  final String page;

  _ContentsRow({required this.anchor, required this.song, required this.page});

  @override
  pw.Widget build(pw.Context context) => pw.Link(
    destination: anchor,
    child: pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: SongbookPdf.contentsRowGap),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Expanded(
            child: pw.RichText(
              text: pw.TextSpan(
                children: <pw.InlineSpan>[
                  pw.TextSpan(
                    text: song.name,
                    style: const pw.TextStyle(fontSize: SongbookPdf.textSize),
                  ),
                  if (song.author.isNotEmpty)
                    pw.TextSpan(
                      text: '${SongbookPdf.detailsSeparator}${song.author}',
                      style: const pw.TextStyle(fontSize: SongbookPdf.textSize, color: SongbookPdf.quietColor),
                    ),
                ],
              ),
            ),
          ),
          pw.SizedBox(
            width: SongbookPdf.pageNumberWidth,
            child: pw.Text(
              page,
              textAlign: pw.TextAlign.right,
              style: const pw.TextStyle(fontSize: SongbookPdf.textSize),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A line of lyrics; a tab line too wide for [size] gets a smaller size of its own instead of wrapping.
final class _LyricsLine extends pw.StatelessWidget {
  final SongbookLineModel line;
  final double size;
  final double contentWidth;
  final _Fonts fonts;

  _LyricsLine({required this.line, required this.size, required this.contentWidth, required this.fonts});

  @override
  pw.Widget build(pw.Context context) {
    if (line.isEmpty) return pw.SizedBox(height: size * (1 + SongbookPdf.lineSpacing));
    final double lineSize = line.isTab && line.width * SongbookPdf.monoAdvance * size > contentWidth
        ? (contentWidth / (line.width * SongbookPdf.monoAdvance)).clamp(SongbookPdf.minTabSize, size)
        : size;
    return pw.RichText(
      softWrap: !line.isTab,
      text: pw.TextSpan(
        style: pw.TextStyle(
          font: fonts.mono,
          fontSize: lineSize,
          lineSpacing: lineSize * SongbookPdf.lineSpacing,
          fontFallback: <pw.Font>[fonts.regular],
        ),
        children: <pw.InlineSpan>[
          for (final SongbookSpanModel span in line.spans)
            pw.TextSpan(
              text: span.text,
              style: span.isChord ? const pw.TextStyle(color: SongbookPdf.chordColor) : null,
            ),
        ],
      ),
    );
  }
}

/// The number of the page at its foot.
final class _PageNumber extends pw.StatelessWidget {
  _PageNumber(pw.Context _);

  @override
  pw.Widget build(pw.Context context) => pw.Align(
    alignment: pw.Alignment.center,
    child: pw.Text(
      '${context.pageNumber}',
      style: const pw.TextStyle(fontSize: SongbookPdf.smallSize, color: SongbookPdf.quietColor),
    ),
  );
}
