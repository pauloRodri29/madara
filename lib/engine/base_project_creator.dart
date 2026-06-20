import 'dart:io';

/// Creates a minimal Flutter-like project scaffold in [targetDir]
/// so that madara can then generate architecture on top of it.
class BaseProjectCreator {
  Future<void> create(Directory targetDir) async {
    final path = targetDir.path;

    // pubspec.yaml
    await _write('$path/pubspec.yaml', _pubspec);

    // lib/main.dart
    await _write('$path/lib/main.dart', _mainDart);

    // android stub (triggers Flutter detection on re-run)
    // await Directory('$path/android').create(recursive: true);

    stdout.writeln('  ✔  Estrutura base Flutter criada em: $path');
  }

  Future<void> _write(String filePath, String content) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  static const _pubspec = '''name: my_flutter_app
description: A new Flutter project.
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: ">=3.0.0"

dependencies:
  flutter:
    sdk: flutter

flutter:
  uses-material-design: true
''';

  static const _mainDart = '''import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      home: Scaffold(
        appBar: AppBar(title: const Text('My App')),
        body: const Center(child: Text('Hello World')),
      ),
    );
  }
}
''';
}
