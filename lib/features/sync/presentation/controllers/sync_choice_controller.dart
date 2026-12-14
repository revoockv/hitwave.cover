import 'package:flutter/widgets.dart' show ValueNotifier;

import '../../domain/entities/sync_change.dart';

/// Which changes of a list are ticked, by the rules between them (some exclude or require each other).
final class SyncChoiceController {
  /// Ids of the ticked changes.
  final ValueNotifier<Set<String>> chosenController = ValueNotifier<Set<String>>(const <String>{});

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
  }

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

  /// Disposes the notifier.
  void dispose() => chosenController.dispose();
}
