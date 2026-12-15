import 'package:flutter/widgets.dart' show ValueNotifier;

import '../../domain/entities/sync_category.dart';
import '../../domain/entities/sync_change.dart';

/// Which changes of a list are ticked, by the rules between them (some exclude or require each other), and which of its
/// sections are closed.
final class SyncChoiceController {
  /// A section with more changes than this starts closed, so a long list can be passed by.
  static const int _openLimit = 20;
  static const String _sectionSeparator = '.';

  /// Ids of the ticked changes.
  final ValueNotifier<Set<String>> chosenController = ValueNotifier<Set<String>>(const <String>{});

  /// The sections ([sectionOf]) whose changes are not shown.
  final ValueNotifier<Set<String>> closedController = ValueNotifier<Set<String>>(const <String>{});

  /// Ids of the changes that cannot be made without another one, by the id of that one.
  final Map<String, List<String>> _dependents = <String, List<String>>{};

  /// Ticks the changes of [changes] that are chosen first.
  void resetChosen(List<SyncChange> changes) {
    _dependents.clear();
    for (final SyncChange change in changes) {
      final String? required = change.requires;
      if (required != null) _dependents.putIfAbsent(required, () => <String>[]).add(change.id);
    }
    chosenController.value = <String>{
      for (final SyncChange change in changes)
        if (change.chosenFirst) change.id,
    };
    final Map<String, int> sizes = <String, int>{};
    for (final SyncChange change in changes) {
      for (final SyncCategory category in SyncCategory.values) {
        if (category.contains(change)) sizes.update(sectionOf(change.direction, category), _plusOne, ifAbsent: _one);
      }
    }
    closedController.value = <String>{
      for (final MapEntry<String, int> size in sizes.entries)
        if (size.value > _openLimit) size.key,
    };
  }

  /// The key of the section of [category] among the changes going in [direction].
  static String sectionOf(SyncDirection direction, SyncCategory category) =>
      '${direction.name}$_sectionSeparator${category.name}';

  /// Shows or hides the changes of [section].
  void toggleClosed(String section) {
    final Set<String> closed = Set<String>.of(closedController.value);
    if (!closed.remove(section)) closed.add(section);
    closedController.value = closed;
  }

  static int _plusOne(int count) => count + 1;

  static int _one() => 1;

  /// Ticks or unticks [change]; ticking it unticks the change it excludes and ticks the one it requires, unticking it
  /// unticks those that require it.
  void setChosen(SyncChange change, bool isChosen) {
    setAllChosen(<SyncChange>[change], isChosen);
  }

  /// Ticks or unticks every one of [changes], as [setChosen] does.
  void setAllChosen(List<SyncChange> changes, bool isChosen) {
    final Set<String> chosen = Set<String>.of(chosenController.value);
    for (final SyncChange change in changes) {
      if (isChosen) {
        chosen.add(change.id);
        final String? excluded = change.excludes;
        if (excluded != null) _untick(chosen, excluded);
        final String? required = change.requires;
        if (required != null) chosen.add(required);
      } else {
        _untick(chosen, change.id);
      }
    }
    chosenController.value = chosen;
  }

  void _untick(Set<String> chosen, String id) {
    chosen
      ..remove(id)
      ..removeAll(_dependents[id] ?? const <String>[]);
  }

  /// Disposes the notifiers.
  void dispose() {
    chosenController.dispose();
    closedController.dispose();
  }
}
