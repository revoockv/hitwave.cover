import 'package:flutter/widgets.dart';
import 'package:watch_it/watch_it.dart';

import '../../domain/entities/sync_change.dart';
import '../controllers/sync_choice_controller.dart';
import '../widgets/sync_changes_widget.dart';

/// The review of [changes], from another device or from a file: keeps which of them are ticked, at first those chosen
/// first, and gives the ticked ones to [onApplyPressed].
final class SyncChoiceWrapper extends WatchingWidget {
  /// Every change.
  final List<SyncChange> changes;

  /// The texts.
  final SyncChangesTexts texts;

  /// Called with the ids of the ticked changes by the button that makes them.
  final void Function(Set<String> chosen) onApplyPressed;

  /// Called by the cancel button.
  final VoidCallback onCancelPressed;

  /// Creates a new [SyncChoiceWrapper].
  const SyncChoiceWrapper({
    super.key,
    required this.changes,
    required this.texts,
    required this.onApplyPressed,
    required this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    final SyncChoiceController syncChoiceController = createOnce(
      _createSyncChoiceController,
      dispose: _disposeSyncChoiceController,
    );
    final Set<String> chosen = watch(syncChoiceController.chosenController).value;
    final Set<String> closed = watch(syncChoiceController.closedController).value;
    return SyncChangesWidget(
      changes: changes,
      chosen: chosen,
      closed: closed,
      sectionOf: SyncChoiceController.sectionOf,
      texts: texts,
      onChosenChanged: syncChoiceController.setChosen,
      onAllChosenChanged: syncChoiceController.setAllChosen,
      onClosedToggled: syncChoiceController.toggleClosed,
      onApplyPressed: () => onApplyPressed(syncChoiceController.chosenController.value),
      onCancelPressed: onCancelPressed,
    );
  }

  SyncChoiceController _createSyncChoiceController() => SyncChoiceController()..resetChosen(changes);

  static void _disposeSyncChoiceController(SyncChoiceController syncChoiceController) => syncChoiceController.dispose();
}
