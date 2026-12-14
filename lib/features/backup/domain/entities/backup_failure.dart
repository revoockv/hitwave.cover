/// What can go wrong with a backup; the presentation layer turns it into text.
enum BackupFailure {
  /// The songs could not be exported.
  exportSongs,

  /// The songs could not be imported.
  importSongs,

  /// The picked file is not a backup of the app.
  notABackup,

  /// The backup could not be shared.
  shareBackup,
}
