import 'dart:convert';

import '../../../../core/data/data_sources/take_audio_codec.dart';
import '../../../history/domain/entities/usage_history.dart';
import '../../../practice/domain/entities/practice_session.dart';
import '../../../recordings/domain/entities/recording.dart';
import '../../../recordings/domain/entities/recording_status.dart';
import '../../../song/domain/entities/cover.dart';
import '../../../song/domain/entities/scroll_speed.dart';
import '../../../song/domain/entities/song.dart';
import 'sync_song_key_model.dart';

/// A recording as another device describes it; its files are fetched separately.
///
/// The names of its files tell their format: FLAC, or WAV from a version before 1.4 (which names them WAV whatever
/// they are, so a device with such a version gets WAV).
final class SyncRecordingModel {
  static const String _idField = 'id';
  static const String _songIdField = 'songId';
  static const String _recordedAtField = 'recordedAt';
  static const String _durationField = 'durationSeconds';
  static const String _keptFromField = 'keptFromSeconds';
  static const String _keptToField = 'keptToSeconds';
  static const String _hasEnhancedField = 'hasEnhanced';
  static const String _rawFileField = 'rawFile';
  static const String _enhancedFileField = 'enhancedFile';
  static const String _separator = '/';
  static const String _unsafeIdError = 'A recording has no usable id';
  static final RegExp _safeId = RegExp(r'^[\w-]+$');

  /// Folder of the files of the recordings in a backup archive.
  static const String archiveFolder = 'recordings';
  static const String _rawSuffix = '_raw';
  static const String _enhancedSuffix = '_enhanced';

  /// Id of the recording (the same on every device).
  final String id;

  /// Id of its song on the device that sent it.
  final String songId;

  /// When it was recorded.
  final DateTime recordedAt;

  /// Length of the raw take in seconds.
  final double durationSeconds;

  /// Start of the kept part in seconds.
  final double keptFromSeconds;

  /// End of the kept part in seconds, or `null` for the end.
  final double? keptToSeconds;

  /// Whether there is an enhanced file.
  final bool hasEnhanced;

  /// Whether the raw file is FLAC (else WAV).
  final bool rawIsFlac;

  /// Whether the enhanced file is FLAC (else WAV).
  final bool enhancedIsFlac;

  /// Creates a [SyncRecordingModel].
  const SyncRecordingModel({
    required this.id,
    required this.songId,
    required this.recordedAt,
    required this.durationSeconds,
    required this.keptFromSeconds,
    required this.keptToSeconds,
    required this.hasEnhanced,
    this.rawIsFlac = false,
    this.enhancedIsFlac = false,
  });

  /// The model of [recording].
  factory SyncRecordingModel.fromEntity(Recording recording) => SyncRecordingModel(
    id: recording.id,
    songId: recording.songId,
    recordedAt: recording.recordedAt,
    durationSeconds: recording.durationSeconds,
    keptFromSeconds: recording.keptFromSeconds,
    keptToSeconds: recording.keptToSeconds,
    hasEnhanced: recording.status == RecordingStatus.enhanced && recording.enhancedPath != null,
    rawIsFlac: TakeAudioCodec.isFlacPath(recording.rawPath),
    enhancedIsFlac: TakeAudioCodec.isFlacPath(recording.enhancedPath ?? ''),
  );

  /// Reads the JSON of another device or of a backup. The id becomes a part of file names, so an id that could lead out
  /// of the folder is refused; the first backups have it only in the name of the raw file.
  factory SyncRecordingModel.fromJson(Map<String, dynamic> json) => SyncRecordingModel(
    id: _idOf(json),
    songId: json[_songIdField] as String,
    recordedAt: DateTime.parse(json[_recordedAtField] as String).toLocal(),
    durationSeconds: (json[_durationField] as num).toDouble(),
    keptFromSeconds: (json[_keptFromField] as num?)?.toDouble() ?? 0,
    keptToSeconds: (json[_keptToField] as num?)?.toDouble(),
    hasEnhanced: json[_hasEnhancedField] as bool? ?? json[_enhancedFileField] != null,
    rawIsFlac: TakeAudioCodec.isFlacPath(json[_rawFileField] as String? ?? ''),
    enhancedIsFlac: TakeAudioCodec.isFlacPath(json[_enhancedFileField] as String? ?? ''),
  );

  /// The JSON to send.
  Map<String, dynamic> toJson() => <String, dynamic>{
    _idField: id,
    _songIdField: songId,
    _recordedAtField: recordedAt.toUtc().toIso8601String(),
    _durationField: durationSeconds,
    _keptFromField: keptFromSeconds,
    _keptToField: keptToSeconds,
    _hasEnhancedField: hasEnhanced,
    _rawFileField: archiveName(rawFile),
    _enhancedFileField: hasEnhanced ? archiveName(enhancedFile) : null,
  };

  /// This recording under another [id].
  SyncRecordingModel withId(String id) => SyncRecordingModel(
    id: id,
    songId: songId,
    recordedAt: recordedAt,
    durationSeconds: durationSeconds,
    keptFromSeconds: keptFromSeconds,
    keptToSeconds: keptToSeconds,
    hasEnhanced: hasEnhanced,
    rawIsFlac: rawIsFlac,
    enhancedIsFlac: enhancedIsFlac,
  );

  /// This recording with WAV files, as a device with a version before 1.4 gets it.
  SyncRecordingModel asWav() => SyncRecordingModel(
    id: id,
    songId: songId,
    recordedAt: recordedAt,
    durationSeconds: durationSeconds,
    keptFromSeconds: keptFromSeconds,
    keptToSeconds: keptToSeconds,
    hasEnhanced: hasEnhanced,
  );

  static String _idOf(Map<String, dynamic> json) {
    final String id =
        json[_idField] as String? ??
        TakeAudioCodec.withoutExtension(
          json[_rawFileField] as String,
        ).replaceFirst(archiveName(''), '').replaceFirst(_rawSuffix, '');
    if (!_safeId.hasMatch(id)) throw const FormatException(_unsafeIdError);
    return id;
  }

  /// Name in a backup archive of the file called [name] in transfers.
  static String archiveName(String name) => '$archiveFolder$_separator$name';

  /// Name of the raw file in transfers.
  String get rawFile => fileName(id, enhanced: false, flac: rawIsFlac);

  /// Name of the enhanced file in transfers.
  String get enhancedFile => fileName(id, enhanced: true, flac: enhancedIsFlac);

  /// Name of a file of the recording [id] in transfers: FLAC, or WAV when not [flac].
  static String fileName(String id, {required bool enhanced, required bool flac}) =>
      '$id${enhanced ? _enhancedSuffix : _rawSuffix}${flac ? TakeAudioCodec.flacExtension : TakeAudioCodec.wavExtension}';
}

/// Everything one device sends to the other: songs, recordings (without files), practice
/// sessions, history and what was deleted on it.
final class SyncSnapshotModel {
  static const String _songsField = 'songs';
  static const String _recordingsField = 'recordings';
  static const String _sessionsField = 'sessions';
  static const String _songsOpenedField = 'songsOpenedAt';
  static const String _coversPlayedField = 'coversPlayedAt';
  static const String _deletedSongsField = 'deletedSongs';
  static const String _deletedCoversField = 'deletedCovers';
  static const String _deletedSessionsField = 'deletedSessions';
  static const String _idField = 'id';
  static const String _authorField = 'author';
  static const String _nameField = 'name';
  static const String _albumField = 'album';
  static const String _lyricsField = 'lyrics';
  static const String _scrollSpeedField = 'scrollSpeed';
  static const String _leadInField = 'leadIn';
  static const String _wideScrollSpeedField = 'wideScrollSpeed';
  static const String _wideLeadInField = 'wideLeadIn';
  static const String _songIdField = 'songId';
  static const String _startedAtField = 'startedAt';
  static const String _secondsField = 'seconds';
  static const String _newSongId = '';
  static const String _versionField = 'version';
  static const String _exportedAtField = 'exportedAt';
  static const String _version = '1.3';
  static const String _flacField = 'flac';
  static const String _indent = '  ';
  static const String _notABackupError = 'Not a backup of the app';

  /// The songs.
  final List<Song> songs;

  /// The recordings.
  final List<SyncRecordingModel> recordings;

  /// The practice sessions.
  final List<PracticeSession> sessions;

  /// The history.
  final UsageHistory history;

  /// The songs deleted on the device.
  final List<SyncSongKeyModel> deletedSongs;

  /// The covers deleted on the device by id, with the time when it is known.
  final Map<String, DateTime?> deletedCovers;

  /// Ids of the practice sessions deleted on the device; empty from a device with an older version of the app.
  final Set<String> deletedSessions;

  /// Whether the device reads takes as FLAC; `false` from a version before 1.4, which gets them as WAV.
  final bool readsFlac;

  /// Creates a [SyncSnapshotModel].
  const SyncSnapshotModel({
    required this.songs,
    required this.recordings,
    required this.sessions,
    required this.history,
    required this.deletedSongs,
    required this.deletedCovers,
    this.deletedSessions = const <String>{},
    this.readsFlac = true,
  });

  /// Reads the JSON text of another device.
  factory SyncSnapshotModel.fromJsonText(String text) =>
      SyncSnapshotModel.fromJson(jsonDecode(text) as Map<String, dynamic>);

  /// Reads the text of a backup file, also of the first versions: they have no practice, history and deletions, and
  /// some hold the JSON once more as a text.
  factory SyncSnapshotModel.fromFileText(String text) {
    try {
      final Object? json = jsonDecode(text);
      return SyncSnapshotModel.fromJson((json is String ? jsonDecode(json) : json) as Map<String, dynamic>);
    } on Exception {
      rethrow;
    } catch (_) {
      // A JSON of something else has other types at the same places.
      throw const FormatException(_notABackupError);
    }
  }

  /// Reads the JSON of another device.
  factory SyncSnapshotModel.fromJson(Map<String, dynamic> json) => SyncSnapshotModel(
    songs: <Song>[
      for (final dynamic song in json[_songsField] as List<dynamic>) songFromJson(song as Map<String, dynamic>),
    ],
    recordings: <SyncRecordingModel>[
      for (final dynamic recording in json[_recordingsField] as List<dynamic>? ?? const <dynamic>[])
        SyncRecordingModel.fromJson(recording as Map<String, dynamic>),
    ],
    sessions: <PracticeSession>[
      for (final dynamic session in json[_sessionsField] as List<dynamic>? ?? const <dynamic>[])
        _session(session as Map<String, dynamic>),
    ],
    history: UsageHistory(
      songsOpened: _usageTimes(_times(json[_songsOpenedField] as Map<String, dynamic>? ?? const <String, dynamic>{})),
      coversPlayed: _usageTimes(_times(json[_coversPlayedField] as Map<String, dynamic>? ?? const <String, dynamic>{})),
    ),
    deletedSongs: <SyncSongKeyModel>[
      for (final dynamic song in json[_deletedSongsField] as List<dynamic>? ?? const <dynamic>[])
        SyncSongKeyModel.fromJson(song as Map<String, dynamic>),
    ],
    deletedCovers: <String, DateTime?>{
      for (final MapEntry<String, dynamic> entry
          in (json[_deletedCoversField] as Map<String, dynamic>? ?? const <String, dynamic>{}).entries)
        entry.key: DateTime.tryParse(entry.value as String? ?? '')?.toLocal(),
    },
    deletedSessions: (json[_deletedSessionsField] as List<dynamic>? ?? const <dynamic>[]).cast<String>().toSet(),
    readsFlac: json[_flacField] == true,
  );

  /// The JSON text to send.
  String toJsonText() => jsonEncode(toJson());

  /// The text of a backup file made at [exportedAt].
  String toFileText(DateTime exportedAt) => const JsonEncoder.withIndent(
    _indent,
  ).convert(<String, dynamic>{_versionField: _version, _exportedAtField: exportedAt.toIso8601String(), ...toJson()});

  /// This snapshot with other [recordings].
  SyncSnapshotModel withRecordings(List<SyncRecordingModel> recordings) => SyncSnapshotModel(
    songs: songs,
    recordings: recordings,
    sessions: sessions,
    history: history,
    deletedSongs: deletedSongs,
    deletedCovers: deletedCovers,
    deletedSessions: deletedSessions,
    readsFlac: readsFlac,
  );

  /// The JSON to send.
  Map<String, dynamic> toJson() => <String, dynamic>{
    _songsField: <Map<String, dynamic>>[for (final Song song in songs) songToJson(song)],
    _recordingsField: <Map<String, dynamic>>[for (final SyncRecordingModel recording in recordings) recording.toJson()],
    _sessionsField: <Map<String, dynamic>>[
      for (final PracticeSession session in sessions)
        <String, dynamic>{
          _idField: session.id,
          _songIdField: session.songId,
          _startedAtField: session.startedAt.toUtc().toIso8601String(),
          _secondsField: session.duration.inSeconds,
        },
    ],
    _songsOpenedField: _encodeTimes(history.songsOpened),
    _coversPlayedField: _encodeTimes(history.coversPlayed),
    _deletedSongsField: <Map<String, dynamic>>[for (final SyncSongKeyModel song in deletedSongs) song.toJson()],
    _deletedCoversField: <String, String?>{
      for (final MapEntry<String, DateTime?> entry in deletedCovers.entries)
        entry.key: entry.value?.toUtc().toIso8601String(),
    },
    _deletedSessionsField: deletedSessions.toList(),
    _flacField: readsFlac,
  };

  /// The JSON of [song].
  static Map<String, dynamic> songToJson(Song song) => <String, dynamic>{
    _idField: song.id,
    _authorField: song.author,
    _nameField: song.name,
    _albumField: song.album,
    _lyricsField: song.lyrics,
    _scrollSpeedField: ScrollSpeed.toStored(song.scrollSpeed),
    _leadInField: song.leadIn,
    _wideScrollSpeedField: ScrollSpeed.toStored(song.wideScrollSpeed),
    _wideLeadInField: song.wideLeadIn,
  };

  /// A song of another device; it keeps its id there only to match its recordings and is added
  /// here with a new one.
  static Song songFromJson(Map<String, dynamic> json) => Song(
    id: json[_idField] as String? ?? _newSongId,
    author: json[_authorField] as String,
    name: json[_nameField] as String,
    album: json[_albumField] as String?,
    lyrics: json[_lyricsField] as String,
    covers: const <Cover>[],
    scrollSpeed: ScrollSpeed.fromStored((json[_scrollSpeedField] as num?)?.toDouble()),
    leadIn: (json[_leadInField] as num?)?.toDouble(),
    wideScrollSpeed: ScrollSpeed.fromStored((json[_wideScrollSpeedField] as num?)?.toDouble()),
    wideLeadIn: (json[_wideLeadInField] as num?)?.toDouble(),
  );

  static PracticeSession _session(Map<String, dynamic> json) => PracticeSession(
    id: json[_idField] as String,
    songId: json[_songIdField] as String,
    startedAt: DateTime.parse(json[_startedAtField] as String).toLocal(),
    duration: Duration(seconds: json[_secondsField] as int),
  );

  static Map<String, DateTime> _times(Map<String, dynamic> json) => <String, DateTime>{
    for (final MapEntry<String, dynamic> entry in json.entries)
      entry.key: DateTime.parse(entry.value as String).toLocal(),
  };

  static List<UsageTime> _usageTimes(Map<String, DateTime> times) => <UsageTime>[
    for (final MapEntry<String, DateTime> entry in times.entries) UsageTime(id: entry.key, at: entry.value),
  ];

  static Map<String, String> _encodeTimes(List<UsageTime> times) => <String, String>{
    for (final UsageTime time in times) time.id: time.at.toUtc().toIso8601String(),
  };
}
