import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/presentation/l10n/app_translations.dart';
import 'package:hitwave.cover/features/sync/domain/entities/song_difference.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_change.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_state.dart';
import 'package:hitwave.cover/features/sync/domain/entities/sync_step.dart';
import 'package:hitwave.cover/features/sync/presentation/controllers/sync_choice_controller.dart';
import 'package:hitwave.cover/features/sync/presentation/l10n/sync_texts.dart';
import 'package:hitwave.cover/features/sync/presentation/widgets/sync_change_widget.dart';
import 'package:hitwave.cover/features/sync/presentation/widgets/sync_changes_widget.dart';

void main() {
  final List<SyncChange> changes = <SyncChange>[
    const SyncChange(
      id: 'a',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toHere,
      subject: SyncSubject.song,
      songTitle: 'Дуже довга назва пісні, яка не влізе — Дуже довгий виконавець',
      count: 3,
    ),
    SyncChange(
      id: 'd',
      kind: SyncChangeKind.delete,
      direction: SyncDirection.toHere,
      subject: SyncSubject.cover,
      songTitle: 'Обійми — Океан Ельзи',
      coverRecordedAt: DateTime(2026, 11, 12, 9),
      deletedAt: DateTime(2026, 11, 14, 20, 5),
    ),
    const SyncChange(
      id: 'u',
      kind: SyncChangeKind.update,
      direction: SyncDirection.toThere,
      subject: SyncSubject.song,
      songTitle: 'Stefania — Kalush',
      differences: <SongDifference>{SongDifference.lyrics, SongDifference.album},
      chosenFirst: false,
    ),
    const SyncChange(
      id: 'p',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toThere,
      subject: SyncSubject.practice,
      songTitle: 'Обійми — Океан Ельзи',
      count: 4,
      practiceTime: Duration(minutes: 75),
    ),
    const SyncChange(
      id: 'b',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toThere,
      subject: SyncSubject.practice,
      songTitle: 'Stefania — Kalush',
      count: 1,
      practiceTime: Duration(minutes: 5),
      restores: true,
      chosenFirst: false,
    ),
    const SyncChange(
      id: 'o',
      kind: SyncChangeKind.add,
      direction: SyncDirection.toThere,
      subject: SyncSubject.songsOpened,
      count: 2,
    ),
  ];

  for (final Locale locale in const <Locale>[Locale('en'), Locale('isv')]) {
    testWidgets('the changes fit a 320 px wide phone in ${locale.languageCode}', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final List<(String, bool)> ticked = <(String, bool)>[];

      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: const <Locale>[Locale('en'), Locale('isv')],
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            TranslationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
          ],
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => SyncChangesWidget(
                changes: changes,
                chosen: const <String>{'a', 'd', 'p'},
                closed: const <String>{},
                sectionOf: SyncChoiceController.sectionOf,
                texts: context.t.syncChanges('Galaxy A07'),
                onChosenChanged: (SyncChange change, bool isChosen) => ticked.add((change.id, isChosen)),
                onAllChosenChanged: (List<SyncChange> _, bool _) {},
                onClosedToggled: (String _) {},
                onApplyPressed: () {},
                onCancelPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Galaxy A07'), findsWidgets);
      await tester.tap(find.textContaining('Stefania').first);
      expect(ticked, <(String, bool)>[('u', true)]);
    });
  }

  testWidgets('a category is ticked as a whole and hidden by its heading', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final List<(String, bool)> ticked = <(String, bool)>[];
    final List<String> toggled = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          TranslationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => SyncChangesWidget(
              changes: changes,
              chosen: const <String>{'p'},
              closed: const <String>{'toThere.history'},
              sectionOf: SyncChoiceController.sectionOf,
              texts: context.t.syncChanges('Galaxy A07'),
              onChosenChanged: (SyncChange _, bool _) {},
              onAllChosenChanged: (List<SyncChange> all, bool isChosen) =>
                  ticked.add((all.map((SyncChange c) => c.id).join(), isChosen)),
              onClosedToggled: toggled.add,
              onApplyPressed: () {},
              onCancelPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('4 sessions, 1 h 15 min'), findsOneWidget);
    // The checkbox of a heading ticks its category, the rest of the heading shows or hides it.
    Finder checkboxOf(String heading) =>
        find.descendant(of: find.widgetWithText(ListTile, heading), matching: find.byType(Checkbox));
    await tester.tap(checkboxOf('Practice statistics'));
    await tester.tap(checkboxOf('Recently opened and played'));
    expect(ticked, <(String, bool)>[('pb', true), ('o', true)]);
    // A hidden category keeps its heading only.
    expect(find.text('Recently opened'), findsNothing);
    await tester.tap(find.text('Practice statistics'));
    expect(toggled, <String>['toThere.practice']);
  });

  testWidgets('thousands of changes build only those on the screen and keep the buttons in reach', (
    WidgetTester tester,
  ) async {
    const int changesCount = 5000;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          TranslationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => SyncChangesWidget(
              changes: <SyncChange>[
                for (int i = 0; i < changesCount; i++)
                  SyncChange(
                    id: '$i',
                    kind: SyncChangeKind.add,
                    direction: i.isEven ? SyncDirection.toHere : SyncDirection.toThere,
                    subject: SyncSubject.song,
                    songTitle: 'Song $i',
                  ),
              ],
              chosen: const <String>{},
              closed: const <String>{},
              sectionOf: SyncChoiceController.sectionOf,
              texts: context.t.syncChanges('Galaxy A07'),
              onChosenChanged: (SyncChange _, bool _) {},
              onAllChosenChanged: (List<SyncChange> _, bool _) {},
              onClosedToggled: (String _) {},
              onApplyPressed: () {},
              onCancelPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byType(SyncChangeWidget, skipOffstage: false).evaluate().length, lessThan(30));
    expect(find.byType(FilledButton).hitTestable(), findsOneWidget);
  });

  test('the device that waits tells its own side: it sends what the other one downloads', () {
    final Translations t = AppLocale.en.buildSync();
    String step(SyncStep step, {required bool isPeer}) =>
        SyncingSyncState(step: step, fraction: null, done: 2, total: 5, isPeer: isPeer, peerName: 'Galaxy').text(t);

    expect(step(SyncStep.downloading, isPeer: false), 'Receiving covers 2 of 5');
    expect(step(SyncStep.downloading, isPeer: true), 'Sending covers 2 of 5');
    expect(step(SyncStep.uploading, isPeer: false), 'Sending covers 2 of 5');
    expect(step(SyncStep.uploading, isPeer: true), 'Receiving covers 2 of 5');
  });
}
