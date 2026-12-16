import '../../../../core/presentation/l10n/app_translations.dart';
import '../../domain/entities/backup_failure.dart';
import '../../domain/entities/songbook_labels.dart';

/// The text of a [BackupFailure] shown to the user.
extension BackupFailureText on BackupFailure {
  /// The text of this failure in the language of [t].
  String text(Translations t) => switch (this) {
    BackupFailure.exportSongs => t.backup.failure.exportSongs,
    BackupFailure.importSongs => t.backup.failure.importSongs,
    BackupFailure.notABackup => t.backup.failure.notABackup,
    BackupFailure.shareBackup => t.backup.failure.shareBackup,
    BackupFailure.exportSongbook => t.backup.failure.exportSongbook,
    BackupFailure.noSongs => t.backup.failure.noSongs,
  };
}

/// The words of the songbook in the language of these [Translations].
extension SongbookTexts on Translations {
  static const int _dateDigits = 2;
  static const String _zero = '0';
  static const String _dateSeparator = '.';

  /// The words printed in a songbook of [songCount] songs made on [date].
  SongbookLabels songbookLabels({required int songCount, required DateTime date}) => SongbookLabels(
    title: backup.songbook.title,
    contents: backup.songbook.contents,
    subtitle: backup.songbook.subtitle(count: songCount, date: _date(date)),
  );

  static String _date(DateTime date) => <String>[
    '${date.day}'.padLeft(_dateDigits, _zero),
    '${date.month}'.padLeft(_dateDigits, _zero),
    '${date.year}',
  ].join(_dateSeparator);
}
