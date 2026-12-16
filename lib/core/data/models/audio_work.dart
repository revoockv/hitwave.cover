import 'audio_work_request_model.dart';
import 'audio_work_result_model.dart';

/// Does one request; `report` gets the progress as JSON text.
typedef AudioWork = AudioWorkResultModel Function(AudioWorkRequestModel request, void Function(String progress) report);
