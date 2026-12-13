import 'dart:io';

import 'package:madara/engine/madara_exception.dart';
import 'package:madara/engine/project_detector.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  final detector = ProjectDetector();

  Matcher notFlutter(String path) => throwsA(isA<MadaraException>()
      .having((e) => e.exitCode, 'exitCode', 1)
      .having((e) => e.message, 'message', contains('não é um projeto Flutter'))
      .having((e) => e.message, 'message', contains(path)));

  test('pasta sem pubspec é erro', () {
    final dir = tempDir();
    expect(() => detector.detect(cwd: dir), notFlutter(dir.path));
  });

  test('pubspec Dart puro é erro (como o do próprio madara)', () {
    final dir = tempDir();
    writeFile(
        dir, 'pubspec.yaml', 'name: cli\ndependencies:\n  args: ^2.0.0\n');
    Directory(p.join(dir.path, 'lib')).createSync();
    expect(() => detector.detect(cwd: dir), notFlutter(dir.path));
  });

  test('pubspec inválido é erro', () {
    final dir = tempDir();
    writeFile(dir, 'pubspec.yaml', 'name: [quebrado\n');
    expect(() => detector.detect(cwd: dir), notFlutter(dir.path));
  });

  test('pubspec Flutter é válido e lê nome e dependências', () {
    final dir = flutterProject(tempDir(),
        name: 'loja',
        extraDeps: '  mobx: ^2.3.0\ndev_dependencies:\n  test: any\n');
    final project = detector.detect(cwd: dir);
    expect(project.name, 'loja');
    expect(p.equals(project.root.path, dir.path), isTrue);
    expect(project.dependencies, containsAll(['flutter', 'mobx']));
    expect(project.hasPackage('test'), isTrue);
    expect(project.usesFvm, isFalse);
  });

  test('subpasta de projeto Flutter é erro: não sobe pastas', () {
    final app = flutterProject(tempDir());
    final lib = Directory(p.join(app.path, 'lib'))..createSync();
    expect(() => detector.detect(cwd: lib), notFlutter(lib.path));
  });

  test('--project válido ignora a pasta atual', () {
    final base = tempDir();
    final app = flutterProject(base);
    final project = detector.detect(projectPath: app.path, cwd: base);
    expect(p.equals(project.root.path, app.path), isTrue);
  });

  test('--project inválido é erro', () {
    final base = tempDir();
    flutterProject(base);
    expect(() => detector.detect(projectPath: base.path, cwd: base),
        notFlutter(base.path));
  });

  test('detecta fvm por .fvmrc', () {
    final app = flutterProject(tempDir());
    writeFile(app, '.fvmrc', '{"flutter": "3.41.4"}');
    expect(detector.detect(cwd: app).usesFvm, isTrue);
  });
}
