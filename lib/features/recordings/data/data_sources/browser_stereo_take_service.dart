import 'dart:typed_data';

import '../../../../core/data/data_sources/app_files_data_source.dart';
import '../../../../core/data/data_sources/audio_worker_data_source.dart';
import '../../../../core/data/models/audio_job.dart';
import '../../../../core/data/models/audio_work_request_model.dart';
import '../../../../core/data/models/audio_work_result_model.dart';
import 'stereo_take_service.dart';

/// [StereoTakeService] of the web version: the comparison runs in the audio worker.
final class BrowserStereoTakeService implements StereoTakeService {
  final AppFilesDataSource _files;
  final AudioWorkerDataSource _worker;

  /// Creates a [BrowserStereoTakeService].
  BrowserStereoTakeService({required this._files, required this._worker});

  @override
  Future<bool> collapseFakeStereo(String path) async {
    final Uint8List take = await _files.read(path);
    final AudioWorkResultModel result = await _worker.run(AudioWorkRequestModel(job: AudioJob.mono, wav: take));
    final Uint8List? mono = result.file;
    if (mono == null) return false;
    await _files.write(path, mono);
    return true;
  }
}
