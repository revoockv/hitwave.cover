import 'dart:typed_data';

import 'enhance_report_model.dart';

/// An enhanced take: the file (FLAC or WAV) and the report about it.
final class EnhancedTakeModel {
  /// The enhanced file.
  final Uint8List file;

  /// What was done.
  final EnhanceReportModel report;

  /// Creates an [EnhancedTakeModel].
  const EnhancedTakeModel({required this.file, required this.report});
}
