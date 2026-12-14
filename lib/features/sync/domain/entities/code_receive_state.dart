import 'sync_change.dart';
import 'sync_failure.dart';
import 'sync_summary.dart';

/// State of a transfer read from the QR codes on the screen of another device.
sealed class CodeReceiveState {
  const CodeReceiveState();
}

/// The codes are being read.
final class ReadingCodesState extends CodeReceiveState {
  /// Part read, from 0 to 1.
  final double fraction;

  /// Creates a [ReadingCodesState].
  const ReadingCodesState(this.fraction);
}

/// Everything was read and compared; the user chooses what to take.
final class ReviewCodesState extends CodeReceiveState {
  /// What can be taken; empty when everything is already here.
  final List<SyncChange> changes;

  /// Creates a [ReviewCodesState].
  const ReviewCodesState(this.changes);
}

/// The chosen changes are being made.
final class ApplyingCodesState extends CodeReceiveState {
  /// Creates an [ApplyingCodesState].
  const ApplyingCodesState();
}

/// The chosen changes are made.
final class DoneCodesState extends CodeReceiveState {
  /// What changed.
  final SyncSummary summary;

  /// Creates a [DoneCodesState].
  const DoneCodesState(this.summary);
}

/// The transfer failed.
final class FailedCodesState extends CodeReceiveState {
  /// What went wrong.
  final SyncFailure failure;

  /// Creates a [FailedCodesState].
  const FailedCodesState(this.failure);
}
