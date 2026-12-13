import 'dart:io';

import 'package:madara/engine/console.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:madara/engine/process_runner.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Console falso: guarda a saída e responde com [answers] em ordem.
class FakeConsole implements Console {
  FakeConsole({this.hasTerminal = false, List<String>? answers})
      : answers = answers ?? [];

  @override
  final bool hasTerminal;
  final List<String> answers;
  final output = StringBuffer();
  final errors = StringBuffer();

  @override
  void out([String line = '']) => output.writeln(line);

  @override
  void err(String line) => errors.writeln(line);

  @override
  void write(String text) => output.write(text);

  @override
  String? readLine() => answers.isEmpty ? null : answers.removeAt(0);
}

/// Executor falso: registra as chamadas; falha para os pacotes em [failing].
class FakeRunner implements ProcessRunner {
  FakeRunner({this.failing = const {}});

  final Set<String> failing;
  final calls = <List<String>>[];

  @override
  Future<RunResult> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async {
    calls.add([executable, ...arguments]);
    final spec = arguments.last;
    final name = spec.split(':').first;
    return failing.contains(name)
        ? const RunResult(1, '', 'sem internet')
        : const RunResult(0, 'ok', '');
  }
}

Directory tempDir() {
  final dir = Directory.systemTemp.createTempSync('madara_test_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return dir;
}

void writeFile(Directory base, String rel, String content) {
  final f = File(p.join(base.path, rel));
  f.parent.createSync(recursive: true);
  f.writeAsStringSync(content);
}

/// Projeto Flutter mínimo (só o pubspec).
Directory flutterProject(Directory parent,
    {String name = 'app', String extraDeps = ''}) {
  final dir = Directory(p.join(parent.path, name))..createSync();
  writeFile(dir, 'pubspec.yaml', '''
name: $name
environment:
  sdk: ^3.5.0
dependencies:
  flutter:
    sdk: flutter
$extraDeps''');
  return dir;
}

/// Repositório de kits falso para os testes de resolução e geração.
KitRepository fakeRepo(Directory base, Map<String, String> kitYamls,
    {Map<String, Map<String, String>> files = const {}, String aliases = ''}) {
  final home = Directory(p.join(base.path, 'madara_home'))..createSync();
  writeFile(home, 'pubspec.yaml', 'name: madara\nversion: 9.9.9\n');
  writeFile(home, 'kits/aliases.yaml', aliases.isEmpty ? '{}' : aliases);
  kitYamls.forEach((name, yaml) {
    writeFile(home, 'kits/$name/kit.yaml', 'name: $name\n$yaml');
    writeFile(home, 'kits/$name/doc.md', '# Kit $name\n');
  });
  files.forEach((kit, map) {
    map.forEach(
        (rel, content) => writeFile(home, 'kits/$kit/files/$rel', content));
  });
  return KitRepository.load(home);
}

/// Raiz do repositório do madara (para testes sobre os kits reais).
Directory get madaraRoot => Directory.current;
