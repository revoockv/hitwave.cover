import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/domain/entities/result.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/code_decoder_data_source.dart';
import 'package:hitwave.cover/features/sync/data/data_sources/code_encoder_data_source.dart';
import 'package:hitwave.cover/features/sync/data/models/code_frame_model.dart';
import 'package:hitwave.cover/features/sync/data/models/code_part_mask.dart';
import 'package:hitwave.cover/features/sync/data/repositories/code_transfer_repository_impl.dart';
import 'package:hitwave.cover/features/sync/domain/entities/code_receive_state.dart';
import 'package:hitwave.cover/features/sync/domain/entities/library_snapshot.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_change.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_failure.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_summary.dart';
import 'package:hitwave.cover/features/sync/domain/repositories/snapshot_repository.dart';
import 'package:logger/logger.dart';

/// A text that does not compress well, so it takes about [parts] codes.
String textOf(int parts, {int seed = 1}) {
  final Random random = Random(seed);
  return base64.encode(<int>[for (int i = 0; i < parts * CodeFrameModel.partSize; i++) random.nextInt(256)]);
}

/// Reads codes from [first] on, missing some by [isMissed]; the text and how many codes were read.
(String, int) transfer(CodeEncoderDataSource encoder, {int first = 0, bool Function()? isMissed}) {
  CodeDecoderDataSource? decoder;
  int read = 0;
  for (int number = first; number < first + encoder.partCount * 10 + 100; number++) {
    if (isMissed?.call() ?? false) continue;
    final CodeFrameModel frame = CodeFrameModel.decode(encoder.frame(number))!;
    decoder ??= CodeDecoderDataSource.startingWith(frame);
    decoder.add(frame);
    read++;
    if (decoder.isComplete) return (decoder.text(), read);
  }
  throw StateError('never complete');
}

final class FakeSnapshots implements SnapshotRepository {
  String text;
  String? opened;
  Set<String>? applied;

  FakeSnapshots(this.text);

  @override
  LibrarySnapshot takeSnapshot({required bool includeCovers}) =>
      LibrarySnapshot(text: text, files: const <LibraryFile>[]);

  @override
  Future<Result<List<SyncChange>, SyncFailure>> openSnapshot({
    required String text,
    required String? filesFolder,
  }) async {
    opened = text;
    return const Result.success(<SyncChange>[
      SyncChange(id: 'x', kind: SyncChangeKind.add, direction: SyncDirection.toHere, subject: SyncSubject.song),
    ]);
  }

  @override
  Future<Result<SyncSummary, SyncFailure>> applySnapshot(Set<String> chosen) async {
    applied = chosen;
    return const Result.success(
      SyncSummary(
        songsReceived: 1,
        coversReceived: 0,
        sessionsReceived: 0,
        songsSent: 0,
        coversSent: 0,
        sessionsSent: 0,
      ),
    );
  }

  @override
  void closeSnapshot() => opened = null;
}

void main() {
  test('every text arrives whole, also a tiny one', () {
    for (final String text in <String>['', 'Обійми', textOf(1), textOf(33), textOf(200)]) {
      final CodeEncoderDataSource encoder = CodeEncoderDataSource.of(text);
      final (String received, int read) = transfer(encoder);
      expect(received, text);
      expect(read, encoder.partCount);
    }
  });

  test('missed codes cost about as many more, wherever the reading starts', () {
    final String text = textOf(300);
    final CodeEncoderDataSource encoder = CodeEncoderDataSource.of(text);
    for (int seed = 0; seed < 5; seed++) {
      final Random random = Random(seed);
      final (String received, int read) = transfer(
        encoder,
        first: seed * 170,
        isMissed: () => random.nextDouble() < 0.4,
      );
      expect(received, text);
      expect(read, lessThan(encoder.partCount * 1.35));
    }
    final (String late, int read) = transfer(encoder, first: 5000);
    expect(late, text);
    expect(read, lessThan(encoder.partCount + 15));
  });

  test('the parts of a mix are the same on every platform', () {
    // The numbers were compared with those of the same code compiled to JavaScript.
    expect(CodePartMask.of(transferId: 0xDEADBEEF, number: 77, partCount: 70), <int>[182494855, 3298357386, 28]);
  });

  test('too much data is refused', () {
    expect(() => CodeEncoderDataSource.of(textOf(CodeFrameModel.maxParts + 1)), throwsFormatException);
  });

  test('codes of something else are ignored', () {
    final Uint8List good = CodeEncoderDataSource.of('a').frame(0);
    expect(CodeFrameModel.decode(utf8.encode('hitwave-sync:abc')), isNull);
    expect(CodeFrameModel.decode(Uint8List.fromList(good)..[0] = 0), isNull);
    expect(CodeFrameModel.decode(Uint8List.sublistView(good, 1)), isNull);
    expect(CodeFrameModel.decode(Uint8List.fromList(good)..setAll(12, <int>[255, 255, 255, 255])), isNull);
  });

  testWidgets('one device shows codes, the other reads them, reviews and applies', (WidgetTester tester) async {
    final FakeSnapshots theirs = FakeSnapshots(textOf(5));
    final FakeSnapshots mine = FakeSnapshots('');
    final CodeTransferRepositoryImpl sender = CodeTransferRepositoryImpl(
      snapshots: theirs,
      logger: Logger(level: Level.off),
    );
    final CodeTransferRepositoryImpl receiver = CodeTransferRepositoryImpl(
      snapshots: mine,
      logger: Logger(level: Level.off),
    );
    receiver.startReceiving();
    expect(sender.startSending().isSuccess, isTrue);
    await receiver.receiveCode(sender.watchShownCode().value!.bytes);
    expect(receiver.watchReceiving().value, isA<ReadingCodesState>());

    // The other device opens the page again after a change: the new data replaces what was read.
    theirs.text = textOf(6, seed: 2);
    sender.startSending();
    for (int i = 0; i < 40 && receiver.watchReceiving().value is ReadingCodesState; i++) {
      await receiver.receiveCode(sender.watchShownCode().value!.bytes);
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(receiver.watchReceiving().value, isA<ReviewCodesState>());
    expect(mine.opened, theirs.text);

    await receiver.applyReceived(<String>{'x'});
    expect(mine.applied, <String>{'x'});
    expect(receiver.watchReceiving().value, isA<DoneCodesState>());

    sender.stopSending();
    expect(sender.watchShownCode().value, isNull);
    receiver.stopReceiving();
    expect(receiver.watchReceiving().value, isA<ReadingCodesState>());
    sender.dispose();
    receiver.dispose();
  });
}
