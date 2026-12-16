import 'dart:io';

import 'package:logger/logger.dart';

import '../../../../core/domain/entities/result.dart';
import '../../domain/entities/recording.dart';
import '../../domain/entities/recording_version.dart';
import '../../domain/entities/shared_song.dart';
import '../../domain/repositories/recording_files_repository.dart';
import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../data_sources/mp3_encoder_service.dart';
import '../../../../core/data/data_sources/system_files_data_source.dart';
import '../../domain/entities/recordings_failure.dart';

/// [RecordingFilesRepository] on the system share sheet, the file manager and an MP3 encoder.
///
/// A cover is shared as MP3 (the library keeps FLAC): the recordings repository makes the MP3s
/// beside the takes right after the enhancement; one still missing is made on sharing.
final class RecordingFilesRepositoryImpl implements RecordingFilesRepository {
  static const String _shareLog = 'ShareRecording: failure — ';
  static const String _folderLog = 'ShowRecordingInFolder: failure — ';
  static const String _extension = '.mp3';
  static const String _encodeLog = 'EncodeMp3: ';
  static const String _successLog = 'success — ';
  static const String _millisecondsLog = ' ms';
  static const String _fallbackName = 'cover';
  static const String _fileSeparator = '-';
  static const String _messageSeparator = ' - ';
  static const String _dateSeparator = '-';
  static const String _nameSeparator = ' ';
  static const String _zero = '0';
  static const int _twoDigits = 2;
  static final RegExp _unsafeCharacters = RegExp(r'[\\/:*?"<>|]');

  final SystemFilesDataSource _system;
  final AppFilesDataSource _files;
  final Mp3EncoderService _encoder;
  final Logger _logger;

  /// Creates a [RecordingFilesRepositoryImpl].
  RecordingFilesRepositoryImpl({
    required this._system,
    required this._files,
    required this._encoder,
    required this._logger,
  });

  @override
  Future<Result<bool, RecordingsFailure>> shareRecording({
    required Recording recording,
    required RecordingVersion version,
    required SharedSong? song,
  }) async {
    final String? enhanced = recording.enhancedPath;
    final String path = version == RecordingVersion.enhanced && enhanced != null ? enhanced : recording.rawPath;
    try {
      if (!await _files.exists(path)) return const Result.failure(RecordingsFailure.fileMissing);
      final String mp3 = await _mp3Of(recording, path);
      return Result.success(
        await _system.shareFile(path: mp3, fileName: fileName(recording, song), text: message(song)),
      );
    } on Exception catch (e) {
      _logger.e('$_shareLog$e');
      return const Result.failure(RecordingsFailure.share);
    }
  }

  /// The MP3 kept beside the take at [takePath]; made now (and kept) when it is not there yet.
  Future<String> _mp3Of(Recording recording, String takePath) async {
    final String mp3 = Mp3EncoderService.mp3PathOf(takePath);
    if (await _files.exists(mp3)) return mp3;
    final Stopwatch stopwatch = Stopwatch()..start();
    await _encoder.encode(takePath: takePath, mp3Path: mp3);
    _logger.i('$_encodeLog$_successLog${recording.id} ${stopwatch.elapsedMilliseconds}$_millisecondsLog');
    return mp3;
  }

  @override
  bool canShowInFolder() => _system.canOpenFolder;

  @override
  Future<Result<void, RecordingsFailure>> showInFolder(Recording recording) async {
    try {
      final bool opened = await _system.openFolder(File(recording.rawPath).parent.path);
      return opened ? Result.ok : const Result.failure(RecordingsFailure.showInFolder);
    } on Exception catch (e) {
      _logger.e('$_folderLog$e');
      return const Result.failure(RecordingsFailure.showInFolder);
    }
  }

  /// The text sent with the file: `Artist - Song`, or `null` when the song is unknown.
  static String? message(SharedSong? song) =>
      song == null ? null : '${song.author.trim()}$_messageSeparator${song.name.trim()}';

  /// `2026-11-12-19-05 Artist-Song.mp3` (recording time, 24 h), without characters a file system
  /// refuses.
  static String fileName(Recording recording, SharedSong? song) {
    final String? title = song == null ? null : '${song.author.trim()}$_fileSeparator${song.name.trim()}';
    final DateTime at = recording.recordedAt;
    final String time = <int>[
      at.year,
      at.month,
      at.day,
      at.hour,
      at.minute,
    ].map((int part) => part.toString().padLeft(_twoDigits, _zero)).join(_dateSeparator);
    final String stem = (title ?? _fallbackName).replaceAll(_unsafeCharacters, _nameSeparator).trim();
    return '$time$_nameSeparator$stem$_extension';
  }
}
