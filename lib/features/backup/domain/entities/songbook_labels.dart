/// The words printed in the songbook, in the language of the app.
final class SongbookLabels {
  /// The title on the first page.
  final String title;

  /// The heading of the contents, also the link back to them on every song page.
  final String contents;

  /// The line under the title, e.g. "Songs: 42 · 16.12.2026".
  final String subtitle;

  /// Creates the labels.
  const SongbookLabels({required this.title, required this.contents, required this.subtitle});
}
