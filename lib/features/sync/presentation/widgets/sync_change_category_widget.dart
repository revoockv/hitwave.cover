import 'package:flutter/material.dart';

import '../../domain/entities/sync_category.dart';
import '../../domain/entities/sync_change.dart';
import 'sync_change_widget.dart';
import 'sync_changes_widget.dart';

/// The changes of one category on one device (its songs, its practice statistics…), under a heading whose checkbox
/// ticks or unticks them all; a sliver that builds only the changes on the screen.
final class SyncChangeCategoryWidget extends StatelessWidget {
  static const String _of = '/';

  /// The category.
  final SyncCategory category;

  /// The changes of the category.
  final List<SyncChange> changes;

  /// The ids of the chosen changes.
  final Set<String> chosen;

  /// The texts.
  final SyncChangesTexts texts;

  /// Called with a change and whether it is now chosen.
  final void Function(SyncChange change, bool isChosen) onChosenChanged;

  /// Called with the changes of the category and whether they are all chosen now.
  final void Function(List<SyncChange> changes, bool isChosen) onAllChosenChanged;

  /// Creates a new [SyncChangeCategoryWidget].
  const SyncChangeCategoryWidget({
    super.key,
    required this.category,
    required this.changes,
    required this.chosen,
    required this.texts,
    required this.onChosenChanged,
    required this.onAllChosenChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int ticked = changes.where((SyncChange change) => chosen.contains(change.id)).length;
    final bool? all = ticked == 0 ? false : (ticked == changes.length ? true : null);
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: CheckboxListTile(
            tristate: true,
            value: all,
            onChanged: (bool? value) => onAllChosenChanged(changes, all != true),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(texts.categoryTitleOf(category), style: theme.textTheme.titleSmall),
            secondary: Text('$ticked$_of${changes.length}', style: theme.textTheme.labelMedium),
          ),
        ),
        SliverList.builder(
          itemCount: changes.length,
          itemBuilder: (BuildContext context, int index) {
            final SyncChange change = changes[index];
            return SyncChangeWidget(
              key: ValueKey<String>(change.id),
              change: change,
              isChosen: chosen.contains(change.id),
              texts: texts,
              onChanged: (bool? value) => onChosenChanged(change, value ?? false),
            );
          },
        ),
      ],
    );
  }
}
