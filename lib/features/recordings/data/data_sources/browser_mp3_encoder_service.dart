import 'dart:typed_data';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/models/audio_job.dart';
import '../../../../core/data/models/audio_work_request_model.dart';
import '../../../../core/data/models/audio_work_result_model.dart';
import 'mp3_encoder_service.dart';

/// [Mp3EncoderService] of the web version: the encoder runs in the audio worker.
final class BrowserMp3EncoderService implements Mp3EncoderService {
  final AppFilesDataSource _files;
  final AudioWorkerDataSource _worker;

  /// Creates a [BrowserMp3EncoderService].
  BrowserMp3EncoderService({required this._files, required this._worker});

  @override
  Future<void> encode({required String takePath, required String mp3Path}) async {
    final Uint8List take = await _files.read(takePath);
    final AudioWorkResultModel result = await _worker.run(AudioWorkRequestModel(job: AudioJob.mp3, file: take));
    await _files.write(mp3Path, result.file!);
  }
}
