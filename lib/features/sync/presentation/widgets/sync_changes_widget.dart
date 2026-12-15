import 'package:flutter/material.dart';

import '../../../../core/presentation/theme.dart';
import '../../domain/entities/sync_category.dart';
import '../../domain/entities/sync_change.dart';
import 'sync_change_group_widget.dart';

/// The texts of [SyncChangesWidget], with the other device's name already in them.
final class SyncChangesTexts {
  /// Title of the review.
  final String titleText;

  /// What to do.
  final String messageText;

  /// Heading of the changes that come to this device.
  final String toHereTitle;

  /// Heading of the changes that go to the other device.
  final String toThereTitle;

  /// Label of the "all" checkbox of a group.
  final String allLabel;

  /// What the button that shows the changes of a category says.
  final String showListLabel;

  /// What the button that hides the changes of a category says.
  final String hideListLabel;

  /// Heading of a category.
  final String Function(SyncCategory category) categoryTitleOf;

  /// Label of the apply button with the number of chosen changes.
  final String Function(int count) applyLabel;

  /// Label of the cancel button.
  final String cancelLabel;

  /// The badge of a change ("new", "deleted", "changed").
  final String Function(SyncChange change) badgeOf;

  /// What a change is about.
  final String Function(SyncChange change) titleOf;

  /// More about a change, or `null`.
  final String? Function(SyncChange change) detailOf;

  /// Creates the texts.
  const SyncChangesTexts({
    required this.titleText,
    required this.messageText,
    required this.toHereTitle,
    required this.toThereTitle,
    required this.allLabel,
    required this.showListLabel,
    required this.hideListLabel,
    required this.categoryTitleOf,
    required this.applyLabel,
    required this.cancelLabel,
    required this.badgeOf,
    required this.titleOf,
    required this.detailOf,
  });
}

/// The changes of a synchronisation, in two groups (to this device, to the other one) by category, each with a
/// checkbox and a coloured badge (add, delete, change), and under the list the buttons that go on or cancel. The changes
/// of a category can be hidden behind its heading.
/// Fills the height it is given.
/// Knows nothing about use cases.
final class SyncChangesWidget extends StatelessWidget {
  /// Every change.
  final List<SyncChange> changes;

  /// Ids of the ticked changes.
  final Set<String> chosen;

  /// The sections whose changes are hidden.
  final Set<String> closed;

  /// The key of the section of a category in a direction.
  final String Function(SyncDirection direction, SyncCategory category) sectionOf;

  /// The texts.
  final SyncChangesTexts texts;

  /// Called with a change and whether it is now ticked.
  final void Function(SyncChange change, bool isChosen) onChosenChanged;

  /// Called with the changes of a group and whether they are all ticked now.
  final void Function(List<SyncChange> changes, bool isChosen) onAllChosenChanged;

  /// Called with a section by the button that shows or hides its changes.
  final ValueChanged<String> onClosedToggled;

  /// Called by the button that makes the ticked changes.
  final VoidCallback onApplyPressed;

  /// Called by the cancel button.
  final VoidCallback onCancelPressed;

  /// Creates a new [SyncChangesWidget].
  const SyncChangesWidget({
    super.key,
    required this.changes,
    required this.chosen,
    required this.closed,
    required this.sectionOf,
    required this.texts,
    required this.onChosenChanged,
    required this.onAllChosenChanged,
    required this.onClosedToggled,
    required this.onApplyPressed,
    required this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<SyncChange> toHere = changes.where(_isToHere).toList();
    final List<SyncChange> toThere = changes.where(_isToThere).toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.all(AppTheme.spacingLarge),
                    sliver: SliverMainAxisGroup(
                      slivers: <Widget>[
                        SliverToBoxAdapter(child: Text(texts.titleText, style: theme.textTheme.titleLarge)),
                        const SliverToBoxAdapter(child: SizedBox(height: AppTheme.spacingSmall)),
                        SliverToBoxAdapter(child: Text(texts.messageText, style: theme.textTheme.bodyMedium)),
                        if (toHere.isNotEmpty)
                          SyncChangeGroupWidget(
                            title: texts.toHereTitle,
                            icon: Icons.south,
                            changes: toHere,
                            chosen: chosen,
                            closed: closed,
                            sectionOf: _sectionOf(SyncDirection.toHere),
                            texts: texts,
                            onChosenChanged: onChosenChanged,
                            onAllChosenChanged: onAllChosenChanged,
                            onClosedToggled: onClosedToggled,
                          ),
                        if (toThere.isNotEmpty)
                          SyncChangeGroupWidget(
                            title: texts.toThereTitle,
                            icon: Icons.north,
                            changes: toThere,
                            chosen: chosen,
                            closed: closed,
                            sectionOf: _sectionOf(SyncDirection.toThere),
                            texts: texts,
                            onChosenChanged: onChosenChanged,
                            onAllChosenChanged: onAllChosenChanged,
                            onClosedToggled: onClosedToggled,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: AppTheme.clearOfSystemBar(
                context,
                const EdgeInsets.symmetric(horizontal: AppTheme.spacingLarge, vertical: AppTheme.spacingSmall),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  FilledButton(onPressed: onApplyPressed, child: Text(texts.applyLabel(chosen.length))),
                  TextButton(onPressed: onCancelPressed, child: Text(texts.cancelLabel)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String Function(SyncCategory category) _sectionOf(SyncDirection direction) =>
      (SyncCategory category) => sectionOf(direction, category);

  static bool _isToHere(SyncChange change) => change.direction == SyncDirection.toHere;

  static bool _isToThere(SyncChange change) => change.direction == SyncDirection.toThere;
}
