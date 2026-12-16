import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/songbook_pdf_data_source.dart';
import 'package:hitwave.cover/features/backup/data/data_sources/songbook_picture_data_source.dart';
import 'package:hitwave.cover/features/backup/data/models/songbook_piece_model.dart';
import 'package:hitwave.cover/features/backup/data/models/songbook_song_model.dart';
import 'package:hitwave.cover/features/backup/domain/entities/songbook_labels.dart';
import 'package:hitwave.cover/features/song/domain/entities/cover.dart';
import 'package:hitwave.cover/features/song/domain/entities/lyrics_chord.dart';
import 'package:hitwave.cover/features/song/domain/entities/song.dart';

Song _song(String name, String lyrics, {String author = 'Author', String? album}) =>
    Song(id: name, author: author, name: name, album: album, lyrics: lyrics, covers: const <Cover>[]);

ByteData _font(String name) => ByteData.sublistView(File('assets/fonts/$name').readAsBytesSync());

const SongbookLabels _labels = SongbookLabels(title: 'Songbook', contents: 'Contents', subtitle: 'Songs');

List<SongbookSongModel> _models(List<Song> songs) => <SongbookSongModel>[
  for (final Song song in songs) SongbookSongModel.fromEntity(song),
];

SongbookJob _job(List<Song> songs) => SongbookJob(
  songs: _models(songs),
  labels: _labels,
  pieces: SongbookPdf.piecesOf(_models(songs), _labels),
  pictures: const <String, SongbookPictureModel>{},
  regular: _font('Roboto-Regular.ttf'),
  bold: _font('Roboto-Bold.ttf'),
  mono: _font('RobotoMono-Regular.ttf'),
);

String _text(SongbookLineModel line) => line.spans.map((SongbookSpanModel span) => span.text).join();

void main() {
  test('a song is split into lines with its chords apart and its tab lines marked', () {
    const String tab = 'e|-----0---3---|\nB|---1---1-----|';
    final SongbookSongModel song = SongbookSongModel.fromEntity(
      _song('Song', 'Am      C\r\nМамо, ${LyricsChord.textMark}A girl\n\n$tab\n\n\n', album: ' '),
    );
    expect(song.title, 'Song — Author');
    expect(song.album, isNull);
    expect(song.lines.map(_text), <String>['Am      C', 'Мамо, A girl', '', tab.split('\n')[0], tab.split('\n')[1]]);
    expect(
      song.lines.first.spans.where((SongbookSpanModel span) => span.isChord).map((SongbookSpanModel span) => span.text),
      <String>['Am', 'C'],
    );
    expect(song.lines[1].spans.any((SongbookSpanModel span) => span.isChord), isFalse);
    expect(song.lines.map((SongbookLineModel line) => line.isTab), <bool>[false, false, false, true, true]);
    expect(song.width, 16);
  });

  test('every song starts on a new page after the contents, a long one goes on over several', () {
    final String long = List<String>.generate(150, (int i) => 'line $i').join('\n');
    final List<int> pages = SongbookPdf.firstPagesOf(
      _job(<Song>[_song('One', 'Am C\nwords'), _song('Long', long), _song('Three', 'la')]),
    );
    expect(pages[0], 2);
    expect(pages[1], 3);
    expect(pages[2], greaterThan(4));
  });

  test('the contents of many songs take several pages, and the songs come after them', () {
    final List<Song> songs = <Song>[for (int i = 0; i < 120; i++) _song('Song $i', 'la')];
    final List<int> pages = SongbookPdf.firstPagesOf(_job(songs));
    expect(pages.first, greaterThan(2));
    expect(pages.last - pages.first, 119);
  });

  test(
    'the fonts of the PDF draw Latin, Cyrillic and Greek; other scripts and combining marks are left to the device',
    () {
      final SongbookGlyphs glyphs = SongbookGlyphs(
        regular: _font('Roboto-Regular.ttf'),
        bold: _font('Roboto-Bold.ttf'),
        mono: _font('RobotoMono-Regular.ttf'),
      );
      bool canDraw(String text, SongbookFont font) => glyphs.canDraw(
        SongbookPieceModel(
          font: font,
          size: 10,
          softWrap: true,
          maxWidth: 100,
          spans: <SongbookPieceSpanModel>[SongbookPieceSpanModel(text, SongbookTone.normal)],
        ),
      );
      for (final SongbookFont font in SongbookFont.values) {
        expect(canDraw('Am  C\tStefania — Стефанія, ђ ѣ αβγ Đ ő', font), isTrue, reason: '$font');
        expect(canDraw('夜に駆ける', font), isFalse, reason: '$font');
        expect(canDraw('حبيبي', font), isFalse, reason: '$font');
        expect(canDraw('שלום', font), isFalse, reason: '$font');
        expect(canDraw('नमस्ते', font), isFalse, reason: '$font');
        expect(canDraw('ქართული', font), isFalse, reason: '$font');
        expect(canDraw('сто\u0301ить', font), isFalse, reason: '$font');
      }
    },
  );

  testWidgets('a line in a script the fonts lack is drawn by the device and fits the page', (
    WidgetTester tester,
  ) async {
    final SongbookPictureModel? picture = await tester.runAsync(
      () => const SongbookPictureDataSource().draw(
        SongbookPieceModel(
          font: SongbookFont.mono,
          size: 10,
          softWrap: false,
          maxWidth: 100,
          spans: <SongbookPieceSpanModel>[
            const SongbookPieceSpanModel('Am ', SongbookTone.chord),
            SongbookPieceSpanModel('夜に駆ける ' * 10, SongbookTone.normal),
          ],
        ),
      ),
    );
    expect(String.fromCharCodes(picture!.png.sublist(1, 4)), 'PNG');
    expect(picture.width, closeTo(100, 0.01));
    expect(picture.height, greaterThan(0));
  });

  test('the book is a PDF', () async {
    final Uint8List pdf = await SongbookPdf.build(_job(<Song>[_song('One', 'Am C\nwords')]));
    expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
    if (Platform.environment['SONGBOOK_SAMPLE'] case final String path) {
      final List<Song> songs = <Song>[
        _song(
          'Stefania',
          '[Intro]\nAm   F   C   G\n\n[Verse 1]\n'
              'Am                F\nСтефанія мамо мамо стефанія\nC                   G\nРозквітає поле, а вона сивіє\n\n'
              'e|-----0-----0-------3-----|\nB|---1---1-----1-------3---|\nG|-2-------2-------0-------|\n\n'
              'Am  F  C  G  x2',
          author: 'Kalush Orchestra',
          album: 'Single',
        ),
        _song('Obijmy', List<String>.generate(80, (int i) => 'Em    C    G    D\nОбійми мене, обійми $i').join('\n')),
        _song('Wide tab', 'e|${'-0-3-5-7-' * 15}|\nB|${'---1---3-' * 15}|', author: 'Test'),
      ];
      File(path).writeAsBytesSync(await SongbookPdf.build(_job(songs)));
    }
  });
}
