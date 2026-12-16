import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/songbook_labels.dart';
import '../models/songbook_piece_model.dart';
import '../models/songbook_song_model.dart';
import 'songbook_picture_data_source.dart';

/// Makes the songbook PDF: a first page with the title and the contents, whose lines link to the songs, then every
/// song from a new page, its lyrics in a fixed-width font so the chords stay over their words and the tabs keep their
/// columns. Each song is a bookmark too, and every song page links back to the contents.
///
/// Text the fonts of the PDF draw (Latin, Cyrillic, Greek…) stays text; any other piece — Chinese, Arabic, Hindi, a
/// stress mark — is drawn by the device into a picture first ([SongbookPictureDataSource]). The PDF itself is made in
/// an isolate where there is one (not in a browser).
final class SongbookPdfDataSource {
  static const String _regularFont = 'assets/fonts/Roboto-Regular.ttf';
  static const String _boldFont = 'assets/fonts/Roboto-Bold.ttf';
  static const String _monoFont = 'assets/fonts/RobotoMono-Regular.ttf';

  final SongbookPictureDataSource _pictures;

  /// Creates a [SongbookPdfDataSource].
  const SongbookPdfDataSource({required this._pictures});

  /// The PDF of [songs], in this order, with [labels].
  Future<Uint8List> make({required List<SongbookSongModel> songs, required SongbookLabels labels}) async {
    final ByteData regular = await rootBundle.load(_regularFont);
    final ByteData bold = await rootBundle.load(_boldFont);
    final ByteData mono = await rootBundle.load(_monoFont);
    final SongbookGlyphs glyphs = SongbookGlyphs(regular: regular, bold: bold, mono: mono);
    final Map<String, SongbookPieceModel> pieces = SongbookPdf.piecesOf(songs, labels);
    final Map<String, SongbookPictureModel> pictures = <String, SongbookPictureModel>{
      for (final MapEntry<String, SongbookPieceModel> piece in pieces.entries)
        if (!glyphs.canDraw(piece.value)) piece.key: await _pictures.draw(piece.value),
    };
    return compute(
      SongbookPdf.build,
      SongbookJob(
        songs: songs,
        labels: labels,
        pieces: pieces,
        pictures: pictures,
        regular: regular,
        bold: bold,
        mono: mono,
      ),
    );
  }
}

/// Which characters the fonts of the PDF draw well: those they have, written left to right, without combining marks
/// (the PDF puts a mark beside its letter, not over it).
final class SongbookGlyphs {
  /// Ranges of the scripts the PDF cannot lay out: right-to-left and those whose letters join or reorder.
  static const List<(int, int)> _complex = <(int, int)>[
    (0x0300, 0x036F), // combining marks, such as the stress mark
    (0x0483, 0x0489), // Cyrillic combining marks
    (0x0590, 0x08FF), // Hebrew, Arabic, Syriac, Thaana…
    (0x0900, 0x0DFF), // the scripts of India and Sri Lanka
    (0x0E00, 0x0FFF), // Thai, Lao, Tibetan
    (0x1000, 0x109F), // Myanmar
    (0x1780, 0x17FF), // Khmer
    (0x1AB0, 0x1AFF), // combining marks
    (0x1DC0, 0x1DFF), // combining marks
    (0x200B, 0x200F), // zero-width and direction marks
    (0x202A, 0x202E), // direction embeddings
    (0x20D0, 0x20FF), // combining marks for symbols
    (0xFB1D, 0xFDFF), // Hebrew and Arabic presentation forms
    (0xFE20, 0xFE2F), // combining half marks
    (0xFE70, 0xFEFF), // Arabic presentation forms
  ];

  final Set<int> _regular;
  final Set<int> _bold;
  final Set<int> _mono;

  /// The characters of the three fonts.
  SongbookGlyphs({required ByteData regular, required ByteData bold, required ByteData mono})
    : _regular = TtfParser(regular).charToGlyphIndexMap.keys.toSet(),
      _bold = TtfParser(bold).charToGlyphIndexMap.keys.toSet(),
      _mono = TtfParser(mono).charToGlyphIndexMap.keys.toSet();

  /// Whether the PDF draws all of [piece] with its fonts.
  bool canDraw(SongbookPieceModel piece) {
    final (Set<int> font, Set<int> fallback) = switch (piece.font) {
      SongbookFont.regular => (_regular, _mono),
      SongbookFont.bold => (_bold, _mono),
      SongbookFont.mono => (_mono, _regular),
    };
    for (final int rune in piece.text.runes) {
      if (_isComplex(rune)) return false;
      if (!font.contains(rune) && !fallback.contains(rune) && !_isSpace(rune)) return false;
    }
    return true;
  }

  static bool _isComplex(int rune) => _complex.any(((int, int) range) => rune >= range.$1 && rune <= range.$2);

  static bool _isSpace(int rune) => String.fromCharCode(rune).trim().isEmpty;
}

/// Everything [SongbookPdf.build] needs, sent to the isolate.
final class SongbookJob {
  /// The songs in the order of the book.
  final List<SongbookSongModel> songs;

  /// The words printed in the book.
  final SongbookLabels labels;

  /// Every piece of text of the book by its key ([SongbookPdf.piecesOf]).
  final Map<String, SongbookPieceModel> pieces;

  /// The pieces drawn by the device, by their keys.
  final Map<String, SongbookPictureModel> pictures;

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
    required this.pieces,
    required this.pictures,
    required this.regular,
    required this.bold,
    required this.mono,
  });
}

/// The layout of the songbook.
abstract final class SongbookPdf {
  static const double _margin = 40;

  /// The width of the text on a page.
  static final double contentWidth = PdfPageFormat.a4.width - 2 * _margin;
  static const double _titleSize = 26;
  static const double _songTitleSize = 18;
  static const double _headingSize = 14;

  /// Size of the text of the contents and the details.
  static const double textSize = 11;
  static const double _smallSize = 9;
  static const double _maxLyricsSize = 10.5;
  static const double _minLyricsSize = 6;
  static const double _minTabSize = 4;

  /// Width of a character of the fixed-width font, in parts of its size (a little more than RobotoMono's 0.6).
  static const double _monoAdvance = 0.61;

  /// Room between the lines of lyrics, in parts of their size.
  static const double lineSpacing = 0.25;
  static const double _gapTiny = 4;
  static const double _gapSmall = 8;
  static const double _gapLarge = 20;

  /// Room above and under a line of the contents.
  static const double contentsRowGap = 3;

  /// Width of the page numbers of the contents.
  static const double pageNumberWidth = 40;

  /// Size of the page numbers.
  static const double smallSize = _smallSize;

  /// The contents and every song can take this many pages at most.
  static const int _maxPages = 1000;
  static const String _contentsAnchor = 'contents';
  static const String _songAnchor = 'song-';
  static const String _detailsSeparator = ' · ';
  static const String _creator = 'Hitwave Cover';

  static const String _titleKey = 'title';
  static const String _subtitleKey = 'subtitle';
  static const String _contentsKey = 'contents';
  static const String _backKey = 'back';
  static const String _rowKey = 'row-';
  static const String _nameKey = 'name-';
  static const String _detailsKey = 'details-';
  static const String _headerKey = 'header-';
  static const String _lineKey = 'line-';
  static const String _keySeparator = '-';

  /// Every piece of text of a book of [songs] with [labels], by a key the layout finds it with.
  static Map<String, SongbookPieceModel> piecesOf(List<SongbookSongModel> songs, SongbookLabels labels) {
    SongbookPieceModel piece(SongbookFont font, double size, List<SongbookPieceSpanModel> spans, {double? width}) =>
        SongbookPieceModel(font: font, size: size, softWrap: true, maxWidth: width ?? contentWidth, spans: spans);
    final Map<String, SongbookPieceModel> pieces = <String, SongbookPieceModel>{
      _titleKey: piece(SongbookFont.bold, _titleSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(labels.title, SongbookTone.normal),
      ]),
      _subtitleKey: piece(SongbookFont.regular, textSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(labels.subtitle, SongbookTone.quiet),
      ]),
      _contentsKey: piece(SongbookFont.bold, _headingSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(labels.contents, SongbookTone.normal),
      ]),
      _backKey: piece(SongbookFont.regular, _smallSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(labels.contents, SongbookTone.link),
      ]),
    };
    for (int index = 0; index < songs.length; index++) {
      final SongbookSongModel song = songs[index];
      pieces['$_rowKey$index'] =
          piece(SongbookFont.regular, textSize, width: contentWidth - pageNumberWidth, <SongbookPieceSpanModel>[
            SongbookPieceSpanModel(song.name, SongbookTone.normal),
            if (song.author.isNotEmpty) SongbookPieceSpanModel('$_detailsSeparator${song.author}', SongbookTone.quiet),
          ]);
      pieces['$_nameKey$index'] = piece(SongbookFont.bold, _songTitleSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(song.name, SongbookTone.normal),
      ]);
      final String details = <String>[
        song.author,
        ?song.album,
      ].where((String part) => part.isNotEmpty).join(_detailsSeparator);
      if (details.isNotEmpty) {
        pieces['$_detailsKey$index'] = piece(SongbookFont.regular, textSize, <SongbookPieceSpanModel>[
          SongbookPieceSpanModel(details, SongbookTone.quiet),
        ]);
      }
      pieces['$_headerKey$index'] = piece(SongbookFont.regular, _smallSize, <SongbookPieceSpanModel>[
        SongbookPieceSpanModel(song.title, SongbookTone.quiet),
      ]);
      final double size = song.width == 0
          ? _maxLyricsSize
          : (contentWidth / (song.width * _monoAdvance)).clamp(_minLyricsSize, _maxLyricsSize);
      for (int line = 0; line < song.lines.length; line++) {
        final SongbookLineModel text = song.lines[line];
        if (text.isEmpty) continue;
        final bool tooWide = text.isTab && text.width * _monoAdvance * size > contentWidth;
        pieces['$_lineKey$index$_keySeparator$line'] = SongbookPieceModel(
          font: SongbookFont.mono,
          size: tooWide ? (contentWidth / (text.width * _monoAdvance)).clamp(_minTabSize, size) : size,
          softWrap: !text.isTab,
          maxWidth: contentWidth,
          spans: <SongbookPieceSpanModel>[
            for (final SongbookSpanModel span in text.spans)
              SongbookPieceSpanModel(span.text, span.isChord ? SongbookTone.chord : SongbookTone.normal),
          ],
        );
      }
    }
    return pieces;
  }

  /// The PDF of [job]. The book is laid out twice: first to learn the page every song starts on, then with those
  /// numbers in the contents (they take the same room, so nothing moves).
  static Future<Uint8List> build(SongbookJob job) {
    final SongbookFonts fonts = SongbookFonts.of(job);
    return _layout(job, fonts, _layout(job, fonts, null).firstPages).document.save();
  }

  /// The page every song of [job] starts on, counted from 1 (the contents come first).
  static List<int> firstPagesOf(SongbookJob job) => _layout(job, SongbookFonts.of(job), null).firstPages;

  static ({pw.Document document, List<int> firstPages}) _layout(
    SongbookJob job,
    SongbookFonts fonts,
    List<int>? pages,
  ) {
    final pw.Document document = pw.Document(
      title: job.labels.title,
      creator: _creator,
      theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold, fontFallback: <pw.Font>[fonts.mono]),
    );
    document.addPage(_contents(job, fonts, pages));
    final List<int> firstPages = <int>[];
    for (int index = 0; index < job.songs.length; index++) {
      firstPages.add(document.document.pdfPageList.pages.length + 1);
      document.addPage(_song(index, job, fonts));
    }
    return (document: document, firstPages: firstPages);
  }

  static pw.MultiPage _contents(SongbookJob job, SongbookFonts fonts, List<int>? pages) => pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_margin),
    maxPages: _maxPages,
    footer: _PageNumber.new,
    build: (pw.Context context) => <pw.Widget>[
      _Piece(job: job, key: _titleKey, fonts: fonts),
      pw.SizedBox(height: _gapTiny),
      _Piece(job: job, key: _subtitleKey, fonts: fonts),
      pw.SizedBox(height: _gapLarge),
      pw.Outline(
        name: _contentsAnchor,
        title: job.labels.contents,
        child: _Piece(job: job, key: _contentsKey, fonts: fonts),
      ),
      pw.SizedBox(height: _gapSmall),
      for (int index = 0; index < job.songs.length; index++)
        _ContentsRow(
          anchor: '$_songAnchor$index',
          name: _Piece(job: job, key: '$_rowKey$index', fonts: fonts),
          page: pages == null ? '' : '${pages[index]}',
        ),
    ],
  );

  static pw.MultiPage _song(int index, SongbookJob job, SongbookFonts fonts) {
    final SongbookSongModel song = job.songs[index];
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
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              if (context.pageNumber == firstPage)
                pw.SizedBox()
              else
                pw.Flexible(
                  child: _Piece(job: job, key: '$_headerKey$index', fonts: fonts),
                ),
              pw.Link(
                destination: _contentsAnchor,
                child: _Piece(job: job, key: _backKey, fonts: fonts),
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
          child: _Piece(job: job, key: '$_nameKey$index', fonts: fonts),
        ),
        if (job.pieces.containsKey('$_detailsKey$index')) ...<pw.Widget>[
          pw.SizedBox(height: _gapTiny),
          _Piece(job: job, key: '$_detailsKey$index', fonts: fonts),
        ],
        pw.SizedBox(height: _gapLarge),
        for (int line = 0; line < song.lines.length; line++)
          song.lines[line].isEmpty
              ? pw.SizedBox(height: _maxLyricsSize * (1 + lineSpacing))
              : _Piece(job: job, key: '$_lineKey$index$_keySeparator$line', fonts: fonts),
      ],
    );
  }
}

/// The fonts of the book, read once in the isolate.
final class SongbookFonts {
  /// The font of the headings and the contents.
  final pw.Font regular;

  /// The bold font of the titles.
  final pw.Font bold;

  /// The fixed-width font of the lyrics.
  final pw.Font mono;

  /// The fonts of [job].
  SongbookFonts.of(SongbookJob job)
    : regular = pw.Font.ttf(job.regular),
      bold = pw.Font.ttf(job.bold),
      mono = pw.Font.ttf(job.mono);
}

/// A piece of text: drawn with the fonts of the PDF, or the picture the device drew of it.
final class _Piece extends pw.StatelessWidget {
  final SongbookJob job;
  final String key;
  final SongbookFonts fonts;

  _Piece({required this.job, required this.key, required this.fonts});

  @override
  pw.Widget build(pw.Context context) {
    final SongbookPictureModel? picture = job.pictures[key];
    if (picture != null) {
      return pw.Align(
        alignment: pw.Alignment.topLeft,
        child: pw.Image(pw.MemoryImage(picture.png), width: picture.width, height: picture.height),
      );
    }
    final SongbookPieceModel piece = job.pieces[key]!;
    final bool isMono = piece.font == SongbookFont.mono;
    return pw.RichText(
      softWrap: piece.softWrap,
      text: pw.TextSpan(
        style: pw.TextStyle(
          font: switch (piece.font) {
            SongbookFont.regular => fonts.regular,
            SongbookFont.bold => fonts.bold,
            SongbookFont.mono => fonts.mono,
          },
          fontSize: piece.size,
          lineSpacing: isMono ? piece.size * SongbookPdf.lineSpacing : null,
          fontFallback: <pw.Font>[if (isMono) fonts.regular else fonts.mono],
        ),
        children: <pw.InlineSpan>[
          for (final SongbookPieceSpanModel span in piece.spans)
            pw.TextSpan(
              text: span.text,
              style: pw.TextStyle(color: PdfColor.fromInt(span.tone.argb)),
            ),
        ],
      ),
    );
  }
}

/// A line of the contents: the name and the author of a song, linked to it, and the page it starts on.
final class _ContentsRow extends pw.StatelessWidget {
  final String anchor;
  final pw.Widget name;
  final String page;

  _ContentsRow({required this.anchor, required this.name, required this.page});

  @override
  pw.Widget build(pw.Context context) => pw.Link(
    destination: anchor,
    child: pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: SongbookPdf.contentsRowGap),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Expanded(child: name),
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

/// The number of the page at its foot.
final class _PageNumber extends pw.StatelessWidget {
  _PageNumber(pw.Context _);

  @override
  pw.Widget build(pw.Context context) => pw.Align(
    alignment: pw.Alignment.center,
    child: pw.Text(
      '${context.pageNumber}',
      style: pw.TextStyle(fontSize: SongbookPdf.smallSize, color: PdfColor.fromInt(SongbookTone.quiet.argb)),
    ),
  );
}
