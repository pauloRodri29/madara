import 'dart:io';
import 'root_finder.dart';

class DetectionResult {
  final bool found;
  final Directory? root;

  const DetectionResult({required this.found, this.root});
}

class ProjectDetector {
  /// Detects a Flutter project starting from the current working directory.
  DetectionResult detect() {
    final root = RootFinder.find();
    if (root != null) {
      return DetectionResult(found: true, root: root);
    }
    return const DetectionResult(found: false);
  }
}
