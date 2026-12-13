import 'dart:io';

import 'package:madara/engine/kit_generator.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:madara/engine/madara_exception.dart';
import 'package:madara/engine/madara_state.dart';
import 'package:madara/engine/state_management.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late Directory base;
  late Directory app;
  late KitRepository repo;
  late FakeConsole console;
  late FakeRunner runner;

  setUp(() {
    base = tempDir();
    app = flutterProject(base);
    repo = fakeRepo(base, {
      'base': 'status: released\ndescription: Base',
      'ui': '''
status: released
requires: [base]
packages: { intl: ^0.20.0 }
tokens:
  primary: { file: lib/core/ui.dart, placeholder: "0xFF000000", format: color }
''',
      'store': '''
status: released
state_variants: true
packages_by_state:
  mobx: { packages: { mobx: ^2.3.0 }, dev_packages: { build_runner: ^2.4.0 } }
  getx: { packages: { get: ^4.6.0 } }
''',
    }, files: {
      'base': {
        'lib/core/base.dart': '// base',
        'test/core/base_test.dart': '// t'
      },
      'ui': {'lib/core/ui.dart': 'const c = 0xFF000000;'},
      'store': {'lib/core/store/store.dart': '// comum'},
    });
    writeFile(
        repo.home, 'kits/store/variants/mobx/lib/core/store/s.dart', '// mobx');
    writeFile(
        repo.home, 'kits/store/variants/getx/lib/core/store/s.dart', '// getx');
    console = FakeConsole();
    runner = FakeRunner();
  });

  KitGenerator generator() => KitGenerator(
        repo: repo,
        console: console,
        runner: runner,
        cwd: app,
        clock: () => DateTime(2026, 12, 13, 10),
      );

  String read(String rel) => File(p.join(app.path, rel)).readAsStringSync();
  bool exists(String rel) => File(p.join(app.path, rel)).existsSync();

  test('gera pasta por kit com dependências, READMEs e madara.yaml', () async {
    await generator().create(const CreateOptions(kits: ['ui'], yes: true));

    expect(exists('madara_kit/base/lib/core/base.dart'), isTrue);
    expect(exists('madara_kit/base/test/core/base_test.dart'), isTrue);
    expect(exists('madara_kit/ui/lib/core/ui.dart'), isTrue);
    expect(
        read('madara_kit/ui/README.md'),
        allOf(
            contains('# Kit ui'),
            contains('## 6.'),
            contains('`intl: ^0.20.0`'),
            contains('Requer, colados antes: `base`')));

    final readme = read('madara_kit/README.md');
    expect(readme.indexOf('1. `base`'), lessThan(readme.indexOf('2. `ui`')));

    final state = MadaraState.load(Directory(p.join(app.path, 'madara_kit')));
    expect(state.kits.keys, ['base', 'ui']);
    expect(state.madaraVersion, '9.9.9');
    expect(state.state, isNull);

    // Nunca escreve na lib/ do projeto.
    expect(Directory(p.join(app.path, 'lib')).existsSync(), isFalse);
  });

  test('aplica token e avisa flag sem kit', () async {
    await generator().create(const CreateOptions(
        kits: ['ui'],
        yes: true,
        tokens: {'primary': '#02A2FF', 'font': 'Inter'}));
    expect(read('madara_kit/ui/lib/core/ui.dart'), 'const c = 0xFF02A2FF;');
    expect(console.output.toString(), contains('--font ignorada'));
  });

  test('kit já gerado: sem terminal e sem flag é erro, sem escrever nada',
      () async {
    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    writeFile(app, 'madara_kit/base/lib/core/base.dart', '// editado');

    await expectLater(
      generator().create(const CreateOptions(kits: ['base'])),
      throwsA(isA<MadaraException>()
          .having((e) => e.message, 'message', contains('--force'))),
    );
    expect(read('madara_kit/base/lib/core/base.dart'), '// editado');
  });

  test('--yes pula kit já gerado; --force substitui', () async {
    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    writeFile(app, 'madara_kit/base/lib/core/base.dart', '// editado');

    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    expect(read('madara_kit/base/lib/core/base.dart'), '// editado');
    expect(console.output.toString(), contains('Pulados (já existiam): base'));

    await generator()
        .create(const CreateOptions(kits: ['base'], force: true, yes: true));
    expect(read('madara_kit/base/lib/core/base.dart'), '// base');
  });

  test('com terminal, pergunta substituir ou pular', () async {
    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    writeFile(app, 'madara_kit/base/lib/core/base.dart', '// editado');
    console = FakeConsole(hasTerminal: true, answers: ['s']);
    await generator().create(const CreateOptions(kits: ['base']));
    expect(read('madara_kit/base/lib/core/base.dart'), '// base');
  });

  test(
      '.gitignore: --yes adiciona; "não" fica registrado e não pergunta de novo',
      () async {
    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    expect(read('.gitignore'), contains('madara_kit/'));

    final other = flutterProject(base, name: 'outro');
    console = FakeConsole(hasTerminal: true, answers: ['n']);
    await KitGenerator(repo: repo, console: console, runner: runner, cwd: other)
        .create(const CreateOptions(kits: ['base']));
    expect(File(p.join(other.path, '.gitignore')).existsSync(), isFalse);

    console = FakeConsole(); // sem terminal: se perguntasse, falharia
    await KitGenerator(repo: repo, console: console, runner: runner, cwd: other)
        .create(const CreateOptions(kits: ['base'], force: true));
  });

  test('arquivo do kit já no projeto aparece no README geral', () async {
    writeFile(app, 'lib/core/base.dart', '// do projeto');
    await generator().create(const CreateOptions(kits: ['base'], yes: true));
    expect(
        read('madara_kit/README.md'), contains('`base`: `lib/core/base.dart`'));
  });

  test('sem kits e sem terminal é erro; com --yes usa os liberados', () async {
    await expectLater(generator().create(const CreateOptions()),
        throwsA(isA<MadaraException>()));
    await generator().create(const CreateOptions(yes: true));
    expect(exists('madara_kit/store/lib/core/store/store.dart'), isTrue);
  });

  test('kit com variantes: --state copia a variante e os pacotes dela',
      () async {
    await generator().create(const CreateOptions(
        kits: ['store'], state: StateManagement.getx, yes: true));
    expect(read('madara_kit/store/lib/core/store/s.dart'), '// getx');
    expect(runner.calls.map((c) => c.last.split(':').first), ['get']);
    expect(MadaraState.load(Directory(p.join(app.path, 'madara_kit'))).state,
        'getx');
  });

  test('kit com variantes sem --state: sugere pelo pubspec (mobx) com --yes',
      () async {
    final mobxApp =
        flutterProject(base, name: 'mobx_app', extraDeps: '  mobx: ^2.3.0\n');
    await KitGenerator(
            repo: repo, console: console, runner: runner, cwd: mobxApp)
        .create(const CreateOptions(kits: ['store'], yes: true));
    expect(
        File(p.join(mobxApp.path, 'madara_kit/store/lib/core/store/s.dart'))
            .readAsStringSync(),
        '// mobx');
    // mobx já está no pubspec; build_runner vai como dev.
    expect(runner.calls, [
      ['flutter', 'pub', 'add', '--dev', runner.calls.single.last],
    ]);
    expect(
        File(p.join(mobxApp.path, 'madara_kit/README.md')).readAsStringSync(),
        contains('build_runner build'));
  });

  test('kit com variantes sem --state e sem terminal é erro', () async {
    await expectLater(
        generator().create(const CreateOptions(kits: ['store'])),
        throwsA(isA<MadaraException>()
            .having((e) => e.message, 'message', contains('--state'))));
  });

  test('pacote que falha vira PACOTE_<nome>.md e pendente', () async {
    runner = FakeRunner(failing: {'intl'});
    await generator().create(const CreateOptions(kits: ['ui'], yes: true));
    expect(
        read('madara_kit/PACOTE_intl.md'),
        allOf(contains('flutter pub add "intl:^0.20.0"'),
            contains('sem internet')));
    final state = MadaraState.load(Directory(p.join(app.path, 'madara_kit')));
    expect(state.pending.keys, ['intl']);
    expect(read('madara_kit/README.md'), contains('PACOTE_intl.md'));
  });

  test('--no-install não chama o flutter e gera a instrução', () async {
    await generator()
        .create(const CreateOptions(kits: ['ui'], yes: true, install: false));
    expect(runner.calls, isEmpty);
    expect(exists('madara_kit/PACOTE_intl.md'), isTrue);
  });
}
