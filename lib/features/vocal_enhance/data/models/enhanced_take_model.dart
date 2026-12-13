import 'dart:typed_data';

import 'enhance_report_model.dart';

/// An enhanced take: the WAV file and the report about it.
final class EnhancedTakeModel {
  /// The enhanced WAV file.
  final Uint8List wav;

  /// What was done.
  final EnhanceReportModel report;

  /// Creates an [EnhancedTakeModel].
  const EnhancedTakeModel({required this.wav, required this.report});
}
