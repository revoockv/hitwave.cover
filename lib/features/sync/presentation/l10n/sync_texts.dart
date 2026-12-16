import '../../../../core/presentation/l10n/app_translations.dart';
import '../../../../core/presentation/theme.dart';
import '../../../practice/presentation/l10n/practice_texts.dart';
import '../../domain/entities/song_difference.dart';
import '../../domain/entities/sync_category.dart';
import '../../domain/entities/sync_change.dart';
import '../../domain/entities/sync_failure.dart';
import '../../domain/entities/sync_state.dart';
import '../../domain/entities/sync_step.dart';
import '../../domain/entities/sync_summary.dart';
import '../widgets/sync_peer_dialog_widget.dart';
import '../widgets/sync_changes_widget.dart';
import '../widgets/sync_qr_widget.dart';
import '../widgets/sync_summary_widget.dart';

/// The text of a [SyncFailure] shown to the user.
extension SyncFailureText on SyncFailure {
  /// The text of this failure in the language of [t].
  String text(Translations t) => switch (this) {
    SyncFailure.emptyCode => t.sync.failure.emptyCode,
    SyncFailure.notACode => t.sync.failure.notACode,
    SyncFailure.notABackup => t.backup.failure.notABackup,
    SyncFailure.tooBigForCodes => t.sync.failure.tooBigForCodes,
    SyncFailure.noNetwork => t.sync.failure.noNetwork,
    SyncFailure.host => t.sync.failure.host,
    SyncFailure.busy => t.sync.failure.busy,
    SyncFailure.nothingWaits => t.sync.failure.nothingWaits,
    SyncFailure.connect => t.sync.failure.connect,
    SyncFailure.interrupted => t.sync.failure.interrupted,
    SyncFailure.cancelled => t.sync.failure.cancelled,
    SyncFailure.peerStopped => t.sync.failure.peerStopped,
  };
}

/// The text of a failed sync shown to the user.
extension FailedSyncStateText on FailedSyncState {
  /// What went wrong in the language of [t]; when the other device stopped, which one and why.
  String text(Translations t) {
    final SyncFailure? reason = peerFailure;
    if (failure != SyncFailure.peerStopped || reason == null) return failure.text(t);
    return t.sync.peerStopped(device: peerName ?? t.sync.anotherDevice, reason: reason.text(t));
  }
}

/// The text of a running sync step shown to the user.
extension SyncingSyncStateText on SyncingSyncState {
  /// The step in the language of [t], as this device sees it: covers the other device downloads are sent from here,
  /// covers it uploads are received here. Its other steps name that device.
  String text(Translations t) {
    final int done = this.done ?? 0;
    final int total = this.total ?? 0;
    if (isPeer && step == SyncStep.downloading) return t.sync.step.uploading(done: done, total: total);
    if (isPeer && step == SyncStep.uploading) return t.sync.step.downloading(done: done, total: total);
    final String text = switch (step) {
      SyncStep.connecting => t.sync.step.connecting,
      SyncStep.reading => t.sync.step.reading,
      SyncStep.applying => t.sync.step.applying,
      SyncStep.downloading => t.sync.step.downloading(done: done, total: total),
      SyncStep.uploading => t.sync.step.uploading(done: done, total: total),
      SyncStep.merging => t.sync.step.merging,
      SyncStep.joined => t.sync.step.joined,
      SyncStep.choosing => t.sync.step.choosing,
    };
    return isPeer ? t.sync.peerStep(device: peerName ?? t.sync.anotherDevice, step: text) : text;
  }
}

/// The title, the detail and the badge of a [SyncChange] shown to the user.
extension SyncChangeText on SyncChange {
  static const String _dateSeparator = '.';
  static const String _timeSeparator = ':';
  static const String _listSeparator = ', ';
  static const String _lineSeparator = '\n';
  static const String _zero = '0';

  /// What is added, deleted or changed, in the language of [t].
  String title(Translations t) {
    final String song = songTitle ?? t.sync.goneSong;
    final DateTime? recordedAt = coverRecordedAt;
    return switch (subject) {
      SyncSubject.songsOpened => t.song.recentlyOpened,
      SyncSubject.coversPlayed => t.song.recentlyPlayed,
      SyncSubject.cover when recordedAt != null => t.sync.coverTitle(song: song, date: _date(recordedAt)),
      SyncSubject.song when kind == SyncChangeKind.add && count > 0 =>
        '${t.sync.songItem(song: song)}$_listSeparator${t.sync.withCovers(n: count)}',
      SyncSubject.song || SyncSubject.cover || SyncSubject.practice => t.sync.songItem(song: song),
    };
  }

  /// When it was deleted, what differs, how much there is or that it was deleted, with the other device named
  /// [peer]; `null` when there is nothing to tell.
  String? detail(Translations t, String peer) {
    final String? amount = switch (subject) {
      SyncSubject.practice =>
        '${t.practiceTexts.sessionsText(count)}$_listSeparator${t.practiceTexts.timeText(practiceTime)}',
      SyncSubject.songsOpened => t.sync.songsCount(n: count),
      SyncSubject.coversPlayed => t.sync.coversCount(n: count),
      SyncSubject.song || SyncSubject.cover => null,
    };
    final String? state = _state(t, peer);
    if (amount == null || state == null) return amount ?? state;
    return '$amount$_lineSeparator$state';
  }

  /// The [detail] of a change that comes from the file called [fileName]: the file does not say which device made it.
  String? detailInFile(Translations t, String fileName) {
    final DateTime? at = deletedAt;
    if (kind != SyncChangeKind.delete || at == null) return detail(t, fileName);
    return t.sync.deletedThereAt(date: _date(at), time: '${_two(at.hour)}$_timeSeparator${_two(at.minute)}');
  }

  String? _state(Translations t, String peer) {
    final DateTime? at = deletedAt;
    if (kind == SyncChangeKind.delete && at != null) {
      final String time = '${_two(at.hour)}$_timeSeparator${_two(at.minute)}';
      return switch (direction) {
        SyncDirection.toThere => t.sync.deletedHereAt(date: _date(at), time: time),
        SyncDirection.toHere => t.sync.deletedThereAtDevice(device: peer, date: _date(at), time: time),
      };
    }
    if (restores) {
      return switch (direction) {
        SyncDirection.toHere => t.sync.restoredHere,
        SyncDirection.toThere => t.sync.restoredThere(device: peer),
      };
    }
    if (kind != SyncChangeKind.update || differences.isEmpty) return null;
    final String list = <String>[
      for (final SongDifference difference in differences)
        switch (difference) {
          SongDifference.lyrics => t.sync.difference.lyrics,
          SongDifference.album => t.sync.difference.album,
        },
    ].join(_listSeparator);
    return switch (direction) {
      SyncDirection.toHere => t.sync.updateHere(list: list, device: peer),
      SyncDirection.toThere => t.sync.updateThere(list: list, device: peer),
    };
  }

  /// The word on the coloured badge: add, bring back, delete or change.
  String badge(Translations t) => switch (kind) {
    SyncChangeKind.add when restores => t.sync.badge.restore,
    SyncChangeKind.add => t.sync.badge.add,
    SyncChangeKind.delete => t.sync.badge.delete,
    SyncChangeKind.update => t.sync.badge.update,
  };

  static String _date(DateTime time) =>
      '${_two(time.day)}$_dateSeparator${_two(time.month)}$_dateSeparator${time.year}';

  static String _two(int part) => part.toString().padLeft(AppTheme.twoDigits, _zero);
}

/// The texts of the sync widgets in the language of these [Translations].
extension SyncWidgetTexts on Translations {
  static const String _separator = ', ';

  /// The texts of the QR code of this device.
  SyncQrTexts get syncQr => SyncQrTexts(
    hintText: sync.qrHint,
    waitingText: sync.waiting,
    copyCodeLabel: sync.copyCode,
    cancelLabel: common.cancel,
  );

  /// The texts of the question what the other device is.
  SyncPeerDialogTexts get syncPeer => SyncPeerDialogTexts(
    titleText: sync.peer.title,
    appLabel: sync.peer.app,
    appHint: sync.peer.appHint,
    codesLabel: sync.peer.codes,
    codesHint: sync.peer.codesHint,
  );

  /// The texts of the review of the changes with the device [peerName].
  SyncChangesTexts syncChanges(String peerName) => SyncChangesTexts(
    titleText: sync.reviewTitle,
    messageText: sync.reviewMessage,
    toHereTitle: sync.toHere(device: peerName),
    toThereTitle: sync.toThere(device: peerName),
    allLabel: sync.all,
    showListLabel: sync.showList,
    hideListLabel: sync.hideList,
    categoryTitleOf: _categoryTitleOf,
    applyLabel: _applyLabel,
    cancelLabel: common.cancel,
    badgeOf: _badgeOf,
    titleOf: _titleOf,
    detailOf: (SyncChange change) => change.detail(this, peerName),
  );

  /// The texts of the review of what can be taken from the file called [fileName].
  SyncChangesTexts importChanges(String fileName) => SyncChangesTexts(
    titleText: backup.reviewTitle,
    messageText: backup.reviewMessage,
    toHereTitle: backup.fromFile(file: fileName),
    toThereTitle: backup.fromFile(file: fileName),
    allLabel: sync.all,
    showListLabel: sync.showList,
    hideListLabel: sync.hideList,
    categoryTitleOf: _categoryTitleOf,
    applyLabel: _importLabel,
    cancelLabel: common.cancel,
    badgeOf: _badgeOf,
    titleOf: _titleOf,
    detailOf: (SyncChange change) => change.detailInFile(this, fileName),
  );

  /// The texts of the review of what another device showed as QR codes.
  SyncChangesTexts get codeChanges => importChanges(sync.anotherDevice);

  /// What an import changed here, counted.
  String importResult(SyncSummary summary) => backup.importResult(
    list:
        _counts(summary.songsReceived, summary.coversReceived, summary.sessionsReceived) +
        _changes(summary.deletedHere, summary.updatedHere),
  );

  /// The texts of the result of a synchronisation, counted.
  SyncSummaryTexts syncSummary(SyncSummary summary) => SyncSummaryTexts(
    titleText: sync.synced,
    receivedTitle: sync.received,
    receivedText:
        _counts(summary.songsReceived, summary.coversReceived, summary.sessionsReceived) +
        _changes(summary.deletedHere, summary.updatedHere),
    sentTitle: sync.sent,
    sentText:
        _counts(summary.songsSent, summary.coversSent, summary.sessionsSent) +
        _changes(summary.deletedThere, summary.updatedThere),
    doneLabel: sync.done,
  );

  /// How to send by QR codes and how long showing everything once takes.
  String codeSendHint(Duration roundTime) => sync.codes.sendHint(n: roundTime.inSeconds + 1);

  /// How much of the codes is read.
  String codeProgress(double fraction) =>
      fraction == 0 ? sync.codes.receiveHint : sync.codes.progress(percent: (fraction * AppTheme.percent).floor());

  String _importLabel(int count) => backup.importChosen(n: count);

  String _applyLabel(int count) => sync.applyChosen(n: count);

  String _categoryTitleOf(SyncCategory category) => switch (category) {
    SyncCategory.songs => song.tabSongs,
    SyncCategory.covers => song.tabCovers,
    SyncCategory.practice => settings.clearPractice,
    SyncCategory.history => settings.clearHistory,
  };

  String _badgeOf(SyncChange change) => change.badge(this);

  String _titleOf(SyncChange change) => change.title(this);

  String _changes(int deleted, int updated) =>
      '$_separator${sync.deletedCount(n: deleted)}$_separator${sync.updatedCount(n: updated)}';

  String _counts(int songs, int covers, int sessions) =>
      '${sync.songsCount(n: songs)}$_separator${sync.coversCount(n: covers)}$_separator${sync.sessionsCount(n: sessions)}';
}
