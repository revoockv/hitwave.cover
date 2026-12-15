import 'dart:typed_data';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/data_sources/take_audio_codec.dart';
import '../../../../core/data/models/audio_job.dart';
import '../../../../core/data/models/audio_work_request_model.dart';
import '../../../../core/data/models/audio_work_result_model.dart';
import 'take_file_service.dart';

/// [TakeFileService] of the web version: the conversions to FLAC run in the audio worker.
final class BrowserTakeFileService implements TakeFileService {
  final AppFilesDataSource _files;
  final AudioWorkerDataSource _worker;

  /// Creates a [BrowserTakeFileService].
  BrowserTakeFileService({required this._files, required this._worker});

  @override
  Future<void> finishTake({required String recordedPath, required String flacPath}) =>
      _convert(AudioJob.take, recordedPath, flacPath);

  @override
  Future<void> toFlac({required String wavPath, required String flacPath}) =>
      _convert(AudioJob.flac, wavPath, flacPath);

  @override
  Future<void> toWav({required String flacPath, required String wavPath}) async =>
      _files.write(wavPath, TakeAudioCodec.wavOf(await _files.read(flacPath)));

  Future<void> _convert(AudioJob job, String from, String to) async {
    final Uint8List take = await _files.read(from);
    final AudioWorkResultModel result = await _worker.run(AudioWorkRequestModel(job: job, file: take));
    await _files.write(to, result.file!);
  }
}
