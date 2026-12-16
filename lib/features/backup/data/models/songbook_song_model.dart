import '../../../song/domain/entities/lyrics_chord.dart';
import '../../../song/domain/entities/song.dart';
import '../../../song/domain/entities/tab_block.dart';

/// A song as the songbook prints it: its title lines and its lyrics line by line, the chords marked.
final class SongbookSongModel {
  static const String _lineBreak = '\n';
  static const String _titleSeparator = ' — ';

  /// The name of the song.
  final String name;

  /// The author, empty when unknown.
  final String author;

  /// The album, `null` when none.
  final String? album;

  /// The lines of the lyrics.
  final List<SongbookLineModel> lines;

  /// Creates a [SongbookSongModel].
  const SongbookSongModel({required this.name, required this.author, required this.album, required this.lines});

  /// The song [song] split into lines, with its chords and the lines of its tabs found.
  factory SongbookSongModel.fromEntity(Song song) {
    final String lyrics = song.lyrics;
    final List<TabBlock> tabs = song.tabs;
    final List<LyricsChord> chords = song.chords;
    final List<SongbookLineModel> lines = <SongbookLineModel>[];
    int chordIndex = 0;
    int lineStart = 0;
    while (lineStart <= lyrics.length) {
      final int breakIndex = lyrics.indexOf(_lineBreak, lineStart);
      final int lineEnd = breakIndex < 0 ? lyrics.length : breakIndex;
      final List<SongbookSpanModel> spans = <SongbookSpanModel>[];
      int at = lineStart;
      while (chordIndex < chords.length && chords[chordIndex].start < lineEnd) {
        final LyricsChord chord = chords[chordIndex++];
        if (chord.start < at) continue;
        if (chord.start > at) spans.add(SongbookSpanModel.of(lyrics.substring(at, chord.start), isChord: false));
        spans.add(SongbookSpanModel.of(chord.text, isChord: true));
        at = chord.end;
      }
      if (lineEnd > at) spans.add(SongbookSpanModel.of(lyrics.substring(at, lineEnd), isChord: false));
      final bool isTab = tabs.any((TabBlock tab) => tab.start <= lineStart && lineStart < tab.end);
      lines.add(SongbookLineModel(spans: spans, isTab: isTab));
      if (breakIndex < 0) break;
      lineStart = breakIndex + 1;
    }
    while (lines.isNotEmpty && lines.last.isEmpty) {
      lines.removeLast();
    }
    return SongbookSongModel(
      name: song.name.trim(),
      author: song.author.trim(),
      album: song.album?.trim().isEmpty ?? true ? null : song.album!.trim(),
      lines: lines,
    );
  }

  /// The name and the author, as the contents and the bookmarks show them.
  String get title => author.isEmpty ? name : '$name$_titleSeparator$author';

  /// Characters in the longest line.
  int get width => lines.fold(0, (int widest, SongbookLineModel line) => line.width > widest ? line.width : widest);
}

/// A line of the lyrics.
final class SongbookLineModel {
  /// Its parts, the chords apart from the words.
  final List<SongbookSpanModel> spans;

  /// Whether it is a line of a tab, which must not wrap.
  final bool isTab;

  /// Creates a [SongbookLineModel].
  const SongbookLineModel({required this.spans, required this.isTab});

  /// Whether nothing but spaces is on it.
  bool get isEmpty => spans.every((SongbookSpanModel span) => span.text.trim().isEmpty);

  /// Characters on it, trailing spaces left out.
  int get width => spans.map((SongbookSpanModel span) => span.text).join().trimRight().length;
}

/// A piece of a line: a chord or the words between chords.
final class SongbookSpanModel {
  static const String _carriageReturn = '\r';
  static const String _tab = '\t';
  static const String _tabSpaces = '    ';

  /// The text, without the marks that keep a chord-like word a word (they have no glyph).
  final String text;

  /// Whether it is a chord.
  final bool isChord;

  /// Creates a [SongbookSpanModel].
  const SongbookSpanModel({required this.text, required this.isChord});

  /// A piece with [text] as written in the lyrics.
  factory SongbookSpanModel.of(String text, {required bool isChord}) => SongbookSpanModel(
    text: text.replaceAll(LyricsChord.textMark, '').replaceAll(_carriageReturn, '').replaceAll(_tab, _tabSpaces),
    isChord: isChord,
  );
}
