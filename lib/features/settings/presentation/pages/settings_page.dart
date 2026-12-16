import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../../../core/domain/entities/result.dart';
import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../../backup/domain/entities/backup_failure.dart';
import '../../../backup/domain/entities/import_review.dart';
import '../../../backup/presentation/di/backup_getters.dart';
import '../../../backup/presentation/l10n/backup_texts.dart';
import '../../../backup/presentation/pages/import_page.dart';
import '../../../backup/presentation/widgets/backup_options_dialog_widget.dart';
import '../../../history/domain/entities/history_failure.dart';
import '../../../history/presentation/di/history_getters.dart';
import '../../../history/presentation/l10n/history_texts.dart';
import '../../../practice/domain/entities/practice_failure.dart';
import '../../../practice/presentation/di/practice_getters.dart';
import '../../../practice/presentation/l10n/practice_texts.dart';
import '../../../recordings/domain/entities/recordings_failure.dart';
import '../../../recordings/presentation/di/recordings_getters.dart';
import '../../../recordings/presentation/pages/enhance_settings_page.dart';
import '../../../recordings/presentation/l10n/recordings_texts.dart';
import '../../../song/domain/entities/song_failure.dart';
import '../../../song/presentation/di/song_getters.dart';
import '../../../song/presentation/l10n/song_texts.dart';
import '../../../sync/domain/entities/sync_summary.dart';
import '../../../sync/presentation/l10n/sync_texts.dart';
import '../../../sync/presentation/pages/sync_page.dart';
import '../../domain/entities/accent_color.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_style.dart';
import '../../domain/entities/settings_failure.dart';
import '../../domain/entities/clearable_data.dart';
import '../../domain/entities/support_failure.dart';
import '../../domain/entities/support_link.dart';
import '../di/settings_getters.dart';
import '../l10n/settings_texts.dart';
import '../widgets/accent_color_picker_widget.dart';
import 'clear_data_dialog_page.dart';
import '../widgets/language_picker_widget.dart';
import '../widgets/theme_picker_widget.dart';
import '../wrappers/storage_usage_wrapper.dart';

/// The app settings: the look, the main color and the language of the app, the data (the space taken in a browser,
/// backup, sync, clearing), the support links.
final class SettingsPage extends WatchingWidget {
  /// Backup status while songs are exported.
  static const String _backupStatusExporting = 'exporting';

  /// Backup status while songs are imported.
  static const String _backupStatusImporting = 'importing';

  /// Height of the backup progress line under the app bar.
  static const double _progressHeight = 2;

  /// Creates the page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppSettings settings = watch(watchSettingsUseCase()).value;
    final String backupStatus = watch(watchBackupStatusUseCase()).value;
    final bool isBackupRunning = backupStatus == _backupStatusExporting || backupStatus == _backupStatusImporting;
    final Translations t = context.t;
    final ThemeData theme = Theme.of(context);
    final TextStyle? sectionStyle = theme.textTheme.titleSmall;
    callOnce((BuildContext _) => refreshStorageUsageUseCase());

    return Scaffold(
      appBar: AppBar(
        title: Text(t.settings.title),
        bottom: isBackupRunning
            ? const PreferredSize(
                preferredSize: Size.fromHeight(_progressHeight),
                child: LinearProgressIndicator(minHeight: _progressHeight),
              )
            : null,
      ),
      body: ListView(
        padding: AppTheme.clearOfSystemBar(context, const EdgeInsets.only(bottom: AppTheme.spacingLarge)),
        children: <Widget>[
          ListTile(title: Text(t.settings.theme, style: sectionStyle)),
          ThemePickerWidget(
            selected: settings.themeStyle,
            labelOf: t.themeStyleLabel,
            onSelected: (AppThemeStyle style) => _onThemeStyleSelected(context, style),
          ),
          ListTile(title: Text(t.settings.accentColor, style: sectionStyle)),
          AccentColorPickerWidget(
            selected: settings.accentColor,
            labelOf: t.accentColorLabel,
            onSelected: (AccentColor color) => _onAccentColorSelected(context, color),
          ),
          const SizedBox(height: AppTheme.spacingMedium),
          ListTile(title: Text(t.settings.language, style: sectionStyle)),
          LanguagePickerWidget(
            selected: settings.language,
            labelOf: t.languageLabel,
            onSelected: (AppLanguage language) => _onLanguageSelected(context, language),
          ),
          ListTile(title: Text(t.settings.recording, style: sectionStyle)),
          ListTile(
            leading: const Icon(Icons.graphic_eq),
            title: Text(t.enhance.open),
            subtitle: Text(t.enhance.openHint),
            onTap: () => _onEnhanceSettingsPressed(context),
          ),
          ListTile(title: Text(t.settings.data, style: sectionStyle)),
          StorageUsageWrapper(usage: watchStorageUsageUseCase(), texts: t.storageUsage),
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: Text(t.song.importSongs),
            subtitle: kIsWeb ? null : Text(t.backup.importHint),
            enabled: !isBackupRunning,
            onTap: () => _onImportPressed(context),
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(t.song.exportSongs),
            enabled: !isBackupRunning,
            onTap: () => _onExportPressed(context),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(t.backup.songbook.open),
            subtitle: Text(t.backup.songbook.hint),
            enabled: !isBackupRunning,
            onTap: () => _onSongbookPressed(context),
          ),
          if (!kIsWeb)
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(t.backup.share),
              subtitle: Text(t.backup.shareHint),
              enabled: !isBackupRunning,
              onTap: () => _onSharePressed(context),
            ),
          ListTile(leading: const Icon(Icons.sync), title: Text(t.song.sync), onTap: () => _onSyncPressed(context)),
          ListTile(
            leading: Icon(Icons.delete_sweep_outlined, color: theme.colorScheme.error),
            title: Text(t.settings.clearData, style: TextStyle(color: theme.colorScheme.error)),
            enabled: !isBackupRunning,
            onTap: () => _onClearDataPressed(context),
          ),
          ListTile(title: Text(t.settings.support, style: sectionStyle)),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(t.settings.writeToSupport),
            subtitle: Text(SupportLink.email.address),
            onTap: () => _onSupportLinkPressed(context, SupportLink.email),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t.settings.project),
            subtitle: Text(t.settings.projectHint),
            onTap: () => _onSupportLinkPressed(context, SupportLink.project),
          ),
        ],
      ),
    );
  }

  Future<void> _onLanguageSelected(BuildContext context, AppLanguage language) =>
      _showSettingsFailure(context, setLanguageUseCase(language));

  Future<void> _onThemeStyleSelected(BuildContext context, AppThemeStyle style) =>
      _showSettingsFailure(context, setThemeStyleUseCase(style));

  Future<void> _onAccentColorSelected(BuildContext context, AccentColor color) =>
      _showSettingsFailure(context, setAccentColorUseCase(color));

  Future<void> _onExportPressed(BuildContext context) async {
    final Translations t = context.t;
    final bool? includeRecordings = await _askIncludeRecordings(context, t.song.exportSongs, t.song.exportQuestion);
    if (includeRecordings == null) return;
    final Result<void, BackupFailure> result = await exportSongsUseCase(
      includeRecordings: includeRecordings,
      pickerTitle: t.backup.exportDialogTitle,
    );
    if (!context.mounted) return;
    _showMessage(
      ScaffoldMessenger.of(context),
      result.when(success: (void _) => t.song.exportDone, failure: (BackupFailure failure) => failure.text(t)),
    );
  }

  /// Makes the PDF songbook of every song and saves it where the user picks.
  Future<void> _onSongbookPressed(BuildContext context) async {
    final Translations t = context.t;
    final Result<void, BackupFailure> result = await exportSongbookUseCase(
      labels: t.songbookLabels(songCount: watchListOfSongsUseCase().value.length, date: DateTime.now()),
      pickerTitle: t.backup.songbook.dialogTitle,
    );
    if (!context.mounted) return;
    _showMessage(
      ScaffoldMessenger.of(context),
      result.when(success: (void _) => t.backup.songbook.done, failure: (BackupFailure failure) => failure.text(t)),
    );
  }

  /// Opens a backup and lets the user choose what to take from it.
  Future<void> _onImportPressed(BuildContext context) async {
    final Translations t = context.t;
    final Result<ImportReview?, BackupFailure> opened = await openImportUseCase();
    final ImportReview review;
    switch (opened) {
      case SuccessResult<ImportReview?, BackupFailure>(:final ImportReview? value):
        if (value == null) return;
        review = value;
      case FailureResult<ImportReview?, BackupFailure>(:final BackupFailure failure):
        if (context.mounted) _showMessage(ScaffoldMessenger.of(context), failure.text(t));
        return;
    }
    if (!context.mounted || review.changes.isEmpty) {
      await cancelImportUseCase();
      if (context.mounted) _showMessage(ScaffoldMessenger.of(context), t.backup.nothingNew);
      return;
    }
    final Result<SyncSummary, BackupFailure>? result = await Navigator.of(context).push(
      MaterialPageRoute<Result<SyncSummary, BackupFailure>>(
        builder: (BuildContext context) => ImportPage(review: review),
      ),
    );
    if (result == null || !context.mounted) return;
    _showMessage(
      ScaffoldMessenger.of(context),
      result.when(success: t.importResult, failure: (BackupFailure failure) => failure.text(t)),
    );
  }

  Future<void> _onSharePressed(BuildContext context) async {
    final Translations t = context.t;
    final bool? includeRecordings = await _askIncludeRecordings(context, t.backup.share, t.backup.shareQuestion);
    if (includeRecordings == null) return;
    final Result<void, BackupFailure> result = await shareBackupUseCase(includeRecordings: includeRecordings);
    if (!context.mounted) return;
    if (result case FailureResult<void, BackupFailure>(:final BackupFailure failure)) {
      _showMessage(ScaffoldMessenger.of(context), failure.text(t));
    }
  }

  /// Asks whether the recordings go too; `null` when cancelled.
  Future<bool?> _askIncludeRecordings(BuildContext context, String title, String message) async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) => BackupOptionsDialogWidget(
        title: title,
        message: message,
        confirmLabel: title,
        includeRecordingsLabel: context.t.backup.includeRecordings,
        recordingsNote: context.t.backup.recordingsNote,
        cancelLabel: context.t.common.cancel,
      ),
    );
  }

  void _onSyncPressed(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext context) => const SyncPage()));
  }

  void _onEnhanceSettingsPressed(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext context) => const EnhanceSettingsPage()));
  }

  Future<void> _onSupportLinkPressed(BuildContext context, SupportLink link) async {
    final Translations t = context.t;
    final Result<void, SupportFailure> result = await openSupportLinkUseCase(link);
    if (!context.mounted) return;
    if (result case FailureResult<void, SupportFailure>(:final SupportFailure failure)) {
      _showMessage(ScaffoldMessenger.of(context), failure.text(t));
    }
  }

  /// Asks what to clear, then clears it; the first failure stops and is shown.
  Future<void> _onClearDataPressed(BuildContext context) async {
    final Translations t = context.t;
    final Set<ClearableData>? chosen = await showDialog<Set<ClearableData>>(
      context: context,
      builder: (BuildContext context) => const ClearDataDialogPage(),
    );
    if (chosen == null || chosen.isEmpty) return;
    final String? failure = await _clear(t, chosen);
    await refreshStorageUsageUseCase();
    if (!context.mounted) return;
    _showMessage(ScaffoldMessenger.of(context), failure ?? t.settings.cleared);
  }

  /// Clears [chosen]; the text of the first failure, or `null` when everything was cleared.
  static Future<String?> _clear(Translations t, Set<ClearableData> chosen) async {
    if (chosen.contains(ClearableData.songs)) {
      final Result<void, SongFailure> songs = await deleteAllSongsUseCase();
      if (songs case FailureResult<void, SongFailure>(:final SongFailure failure)) return failure.text(t);
    }
    if (chosen.contains(ClearableData.covers)) {
      final Result<void, RecordingsFailure> covers = await deleteAllRecordingsUseCase();
      if (covers case FailureResult<void, RecordingsFailure>(:final RecordingsFailure failure)) return failure.text(t);
    }
    if (chosen.contains(ClearableData.practice)) {
      final Result<void, PracticeFailure> practice = await clearPracticeUseCase();
      if (practice case FailureResult<void, PracticeFailure>(:final PracticeFailure failure)) return failure.text(t);
    }
    if (chosen.contains(ClearableData.history)) {
      final Result<void, HistoryFailure> history = await clearHistoryUseCase();
      if (history case FailureResult<void, HistoryFailure>(:final HistoryFailure failure)) return failure.text(t);
    }
    return null;
  }

  /// Waits for [saving] and shows its failure, if any.
  static Future<void> _showSettingsFailure(BuildContext context, Future<Result<void, SettingsFailure>> saving) async {
    final Translations t = context.t;
    final Result<void, SettingsFailure> result = await saving;
    if (!context.mounted) return;
    if (result case FailureResult<void, SettingsFailure>(:final SettingsFailure failure)) {
      _showMessage(ScaffoldMessenger.of(context), failure.text(t));
    }
  }

  static void _showMessage(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
