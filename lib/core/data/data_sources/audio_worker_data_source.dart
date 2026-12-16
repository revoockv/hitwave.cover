import 'dart:async';
import 'dart:typed_data';

import 'package:universal_html/html.dart' as html;

import '../../domain/entities/disposable_resource.dart';
import '../models/audio_work.dart';
import '../models/audio_work_request_model.dart';
import '../models/audio_work_result_model.dart';
import '../models/audio_worker_message.dart';

/// Runs the long calculations on audio of the web version in a Web Worker, so the page keeps moving (a browser has no
/// isolates).
///
/// The worker is `audio_worker.js`, compiled from `lib/audio_worker.dart` by `tool/build_web.sh`. Without it (a plain
/// `flutter run -d chrome`) the same work runs in the page, which stands still meanwhile.
final class AudioWorkerDataSource implements DisposableResource {
  static const String _script = 'audio_worker.js';
  static const String _stoppedError = 'The audio worker stopped';

  final AudioWork _workInPage;

  Future<html.Worker?>? _worker;
  final Map<int, _Request> _requests = <int, _Request>{};
  int _lastId = 0;

  /// Creates the data source; [workInPage] does the work when there is no worker.
  AudioWorkerDataSource({required this._workInPage});

  /// Runs [request]; throws a [FormatException] with the explanation when it fails.
  Future<AudioWorkResultModel> run(AudioWorkRequestModel request, {void Function(String progress)? onProgress}) async {
    final html.Worker? worker = await (_worker ??= _start());
    if (worker == null) {
      // Lets the page show that the work starts.
      return Future<AudioWorkResultModel>(() => _workInPage(request, (String progress) => onProgress?.call(progress)));
    }
    final int id = ++_lastId;
    final _Request pending = _requests[id] = _Request(onProgress);
    worker.postMessage(
      <String, Object>{
        AudioWorkerMessage.id: id,
        AudioWorkerMessage.job: request.job.name,
        AudioWorkerMessage.bytes: request.file,
        AudioWorkerMessage.text: request.arguments,
      },
      // Handed over, not copied: a take has tens of megabytes.
      <Object>[request.file.buffer],
    );
    return pending.result.future;
  }

  /// Stops the worker; what it was doing fails.
  @override
  Future<void> dispose() async {
    final html.Worker? worker = await _worker;
    _stop(worker);
  }

  /// The running worker, or `null` when there is none to run.
  Future<html.Worker?> _start() async {
    final Completer<html.Worker?> started = Completer<html.Worker?>();
    final html.Worker worker = html.Worker(_script);
    worker.onMessage.listen((html.MessageEvent event) {
      final Map<dynamic, dynamic> message = event.data as Map<dynamic, dynamic>;
      if (message[AudioWorkerMessage.kind] == AudioWorkerMessage.ready) {
        if (!started.isCompleted) started.complete(worker);
      } else {
        _onAnswer(message);
      }
    });
    worker.onError.listen((html.Event _) {
      if (started.isCompleted) {
        _stop(worker);
      } else {
        started.complete(null);
      }
    });
    return started.future;
  }

  void _onAnswer(Map<dynamic, dynamic> message) {
    final int id = (message[AudioWorkerMessage.id] as num).toInt();
    final String text = message[AudioWorkerMessage.text] as String;
    switch (message[AudioWorkerMessage.kind]) {
      case AudioWorkerMessage.progress:
        _requests[id]?.onProgress?.call(text);
      case AudioWorkerMessage.done:
        _requests
            .remove(id)
            ?.result
            .complete(AudioWorkResultModel(file: message[AudioWorkerMessage.bytes] as Uint8List?, report: text));
      case AudioWorkerMessage.failed:
        _requests.remove(id)?.result.completeError(FormatException(text));
    }
  }

  /// Ends [worker]; the next request starts a new one.
  void _stop(html.Worker? worker) {
    worker?.terminate();
    _worker = null;
    final List<_Request> stopped = _requests.values.toList();
    _requests.clear();
    for (final _Request request in stopped) {
      request.result.completeError(const FormatException(_stoppedError));
    }
  }
}

/// A request the worker has not answered yet.
final class _Request {
  final Completer<AudioWorkResultModel> result = Completer<AudioWorkResultModel>();
  final void Function(String progress)? onProgress;

  _Request(this.onProgress);
}
