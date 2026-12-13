import 'dart:typed_data';

/// One component found (or not) in the return photo.
class Detection {
  const Detection({required this.label, required this.found, this.confidence});

  final String label;
  final bool found;

  /// 0..1 when a model produced the result, null for a manual check.
  final double? confidence;
}

/// Service interface for the AI return check (FR-9 to FR-11).
///
/// TODO(sprint-03): implement against the YOLO inspection service (Python,
/// FastAPI) and use it in `ReturnScreen`. Until then the return screen draws
/// its boxes from the student's manual checklist and shows no confidence.
abstract class ReturnDetector {
  Future<List<Detection>> detect({
    required Uint8List photo,
    required List<String> expectedComponents,
  });
}
