import 'package:flutter/material.dart';
import '../../../../core/presentation/theme.dart';
import '../../domain/entities/sync_category.dart';
import '../../domain/entities/sync_change.dart';
import 'sync_change_category_widget.dart';
import 'sync_changes_widget.dart';

/// The changes made on one device, under a heading with "all" checkbox, by category; a sliver that builds only the
/// changes on the screen, as there may be thousands.
final class SyncChangeGroupWidget extends StatelessWidget {
  /// Title of the group ("to here", "to there").
  final String title;

  /// Icon before the title.
  final IconData icon;

  /// The changes of the group.
  final List<SyncChange> changes;

  /// The ids of the chosen changes.
  final Set<String> chosen;

  /// The sections whose changes are hidden.
  final Set<String> closed;

  /// The key of the section of a category of this group.
  final String Function(SyncCategory category) sectionOf;

  /// The texts.
  final SyncChangesTexts texts;

  /// Called with a change and whether it is now chosen.
  final void Function(SyncChange change, bool isChosen) onChosenChanged;

  /// Called with the changes of the group and whether they are all chosen now.
  final void Function(List<SyncChange> changes, bool isChosen) onAllChosenChanged;

  /// Called with a section by the button that shows or hides its changes.
  final ValueChanged<String> onClosedToggled;

  /// Creates a new [SyncChangeGroupWidget].
  const SyncChangeGroupWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.changes,
    required this.chosen,
    required this.closed,
    required this.sectionOf,
    required this.texts,
    required this.onChosenChanged,
    required this.onAllChosenChanged,
    required this.onClosedToggled,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int ticked = changes.where((SyncChange change) => chosen.contains(change.id)).length;
    final bool? all = ticked == 0 ? false : (ticked == changes.length ? true : null);
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppTheme.spacingLarge, bottom: AppTheme.spacingSmall),
            child: Row(
              children: <Widget>[
                Icon(icon, size: AppTheme.spacingMedium + AppTheme.spacingTiny, color: theme.colorScheme.primary),
                const SizedBox(width: AppTheme.spacingSmall),
                Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                Text(texts.allLabel, style: theme.textTheme.labelMedium),
                Checkbox(
                  tristate: true,
                  value: all,
                  onChanged: (bool? value) => onAllChosenChanged(changes, all != true),
                ),
              ],
            ),
          ),
        ),
        for (final SyncCategory category in SyncCategory.values)
          if (changes.any(category.contains))
            SyncChangeCategoryWidget(
              category: category,
              changes: changes.where(category.contains).toList(),
              chosen: chosen,
              isClosed: closed.contains(sectionOf(category)),
              texts: texts,
              onChosenChanged: onChosenChanged,
              onAllChosenChanged: onAllChosenChanged,
              onClosedToggled: () => onClosedToggled(sectionOf(category)),
            ),
      ],
    );
  }
}
