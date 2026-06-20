import 'dart:io';

class RootFinder {
  /// Walks up from [startDir] looking for a Flutter project root.
  /// Returns the root Directory, or null if nothing is found.
  static Directory? find({Directory? startDir}) {
    var dir = startDir ?? Directory.current;

    while (true) {
      if (_isFlutterRoot(dir)) return dir;

      final parent = dir.parent;
      if (parent.path == dir.path) return null; // filesystem root
      dir = parent;
    }
  }

  static bool _isFlutterRoot(Directory dir) {
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (!pubspec.existsSync()) return false;

    final lib = Directory('${dir.path}/lib');
    // final android = Directory('${dir.path}/android');
    // final ios = Directory('${dir.path}/ios');

    // return lib.existsSync() || android.existsSync() || ios.existsSync();
    return lib.existsSync();
  }
}
