import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_change.dart';
import 'package:hitwave.cover/features/sync/presentation/controllers/sync_choice_controller.dart';

void main() {
  const SyncChange delete = SyncChange(
    id: 'delete',
    kind: SyncChangeKind.delete,
    direction: SyncDirection.toHere,
    subject: SyncSubject.song,
    excludes: 'restore',
  );
  const SyncChange restore = SyncChange(
    id: 'restore',
    kind: SyncChangeKind.add,
    direction: SyncDirection.toThere,
    subject: SyncSubject.song,
    restores: true,
    excludes: 'delete',
    chosenFirst: false,
  );
  const SyncChange cover = SyncChange(
    id: 'cover',
    kind: SyncChangeKind.add,
    direction: SyncDirection.toHere,
    subject: SyncSubject.cover,
  );

  test('starts with the changes chosen first; ticking one unticks the one it excludes', () {
    final SyncChoiceController controller = SyncChoiceController()
      ..resetChosen(const <SyncChange>[delete, restore, cover]);
    expect(controller.chosenController.value, <String>{'delete', 'cover'});

    controller.setChosen(restore, true);
    expect(controller.chosenController.value, <String>{'restore', 'cover'});

    controller.setAllChosen(const <SyncChange>[delete, cover], false);
    expect(controller.chosenController.value, <String>{'restore'});

    controller.setAllChosen(const <SyncChange>[delete, cover], true);
    expect(controller.chosenController.value, <String>{'delete', 'cover'});
    controller.dispose();
  });

  test('practice of a song that is not there yet is ticked with the song and unticked with it', () {
    const SyncChange song = SyncChange(
      id: 'song',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toHere,
      subject: SyncSubject.song,
    );
    const SyncChange practice = SyncChange(
      id: 'practice',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toHere,
      subject: SyncSubject.practice,
      requires: 'song',
    );
    final SyncChoiceController controller = SyncChoiceController()
      ..resetChosen(const <SyncChange>[song, practice, cover]);

    controller.setChosen(song, false);
    expect(controller.chosenController.value, <String>{'cover'});

    controller.setAllChosen(const <SyncChange>[practice], true);
    expect(controller.chosenController.value, <String>{'song', 'practice', 'cover'});

    controller.setChosen(practice, false);
    expect(controller.chosenController.value, <String>{'song', 'cover'});
    controller.dispose();
  });

  test('a long section starts hidden, a short one shown, and each opens and closes', () {
    final SyncChoiceController controller = SyncChoiceController()
      ..resetChosen(<SyncChange>[
        for (int i = 0; i < 21; i++)
          SyncChange(id: '$i', kind: SyncChangeKind.add, direction: SyncDirection.toHere, subject: SyncSubject.song),
        cover,
      ]);
    expect(controller.closedController.value, <String>{'toHere.songs'});

    controller.toggleClosed('toHere.songs');
    controller.toggleClosed('toHere.covers');
    expect(controller.closedController.value, <String>{'toHere.covers'});
    controller.dispose();
  });
}
