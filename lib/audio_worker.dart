import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'audio_work.dart';
import 'core/data/models/audio_job.dart';
import 'core/data/models/audio_work_request_model.dart';
import 'core/data/models/audio_work_result_model.dart';
import 'core/data/models/audio_worker_message.dart';

/// The audio worker of the web version: `tool/build_web.sh` compiles this file to `audio_worker.js`, and
/// `AudioWorkerDataSource` starts it and sends it the work.
void main() {
  final web.DedicatedWorkerGlobalScope scope = globalContext as web.DedicatedWorkerGlobalScope;
  scope.onmessage = ((web.MessageEvent event) => _onRequest(scope, event.data! as JSObject)).toJS;
  scope.postMessage(_message(AudioWorkerMessage.ready));
}

void _onRequest(web.DedicatedWorkerGlobalScope scope, JSObject message) {
  final JSAny? id = message[AudioWorkerMessage.id];
  try {
    final AudioWorkResultModel result = runAudioWork(
      AudioWorkRequestModel(
        job: AudioJob.values.byName((message[AudioWorkerMessage.job]! as JSString).toDart),
        file: (message[AudioWorkerMessage.bytes]! as JSUint8Array).toDart,
        arguments: (message[AudioWorkerMessage.text]! as JSString).toDart,
      ),
      (String progress) => scope.postMessage(_message(AudioWorkerMessage.progress, id: id, text: progress)),
    );
    final JSObject answer = _message(AudioWorkerMessage.done, id: id, text: result.report);
    final Uint8List? file = result.file;
    if (file == null) {
      scope.postMessage(answer);
    } else {
      // Only the file itself, not a bigger buffer it may be a part of; it is handed over, not copied.
      final bool isWhole = file.lengthInBytes == file.buffer.lengthInBytes;
      final Uint8List bytes = isWhole ? file : Uint8List.fromList(file);
      answer[AudioWorkerMessage.bytes] = bytes.toJS;
      scope.postMessage(answer, <JSAny>[bytes.buffer.toJS].toJS);
    }
  } on Object catch (e) {
    scope.postMessage(_message(AudioWorkerMessage.failed, id: id, text: e.toString()));
  }
}

JSObject _message(String kind, {JSAny? id, String text = ''}) => JSObject()
  ..[AudioWorkerMessage.kind] = kind.toJS
  ..[AudioWorkerMessage.id] = id
  ..[AudioWorkerMessage.text] = text.toJS;
