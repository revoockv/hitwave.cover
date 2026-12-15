import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/browser_files_data_source.dart';
import 'package:hitwave.cover/core/data/data_sources/local_storage_service.dart';
import 'package:hive_ce/hive_ce.dart';

void main() {
  late Directory directory;
  late BrowserFilesDataSource files;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('browser_files');
    Hive.init(directory.path);
    files = await BrowserFilesDataSource(storage: LocalStorageService()).init();
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('the space used follows writing, overwriting and deleting', () async {
    expect(await files.usedBytes(), 0);
    await files.write('takes/a_raw.flac', Uint8List(100));
    await files.write('takes/b_raw.flac', Uint8List(50));
    await files.write('other.wav', Uint8List(7));
    expect(await files.usedBytes(), 157);
    await files.write('takes/a_raw.flac', Uint8List(10));
    expect(await files.usedBytes(), 67);
    await files.delete('other.wav');
    expect(await files.usedBytes(), 60);
    await files.deleteFolder('takes');
    expect(await files.usedBytes(), 0);
  });

  test('files kept before the sizes were counted are measured once', () async {
    await files.write('takes/a_raw.wav', Uint8List(300));
    await files.write('takes/b_raw.wav', Uint8List(20));
    await Hive.box<dynamic>('file_sizes').clear();
    expect(await files.usedBytes(), 320);
    expect(Hive.box<dynamic>('file_sizes').get('takes/a_raw.wav'), 300);
  });
}
