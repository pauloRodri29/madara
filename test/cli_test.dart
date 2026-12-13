import 'dart:io';

import 'package:madara/commands/madara_command_runner.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late FakeConsole console;
  late FakeRunner runner;

  Future<int> madara(List<String> args, {required Directory cwd}) =>
      MadaraCommandRunner(MadaraContext(
        console: console,
        processRunner: runner,
        cwd: cwd,
        loadRepo: () async => KitRepository.load(madaraRoot),
      )).execute(args);

  setUp(() {
    console = FakeConsole();
    runner = FakeRunner();
  });

  test('create motion dentro do próprio madara: código 1 e mensagem da 3.1',
      () async {
    expect(await madara(['create', 'motion'], cwd: madaraRoot), 1);
    expect(console.errors.toString(), contains('não é um projeto Flutter'));
    expect(
        Directory(p.join(madaraRoot.path, 'madara_kit')).existsSync(), isFalse);
  });

  test('create motion num projeto Flutter gera a madara_kit/', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['create', 'motion', '--yes'], cwd: app), 0);
    expect(File(p.join(app.path, 'madara_kit/README.md')).existsSync(), isTrue);
    expect(
        File(p.join(app.path, 'madara_kit/analysis_options.yaml'))
            .readAsStringSync(),
        contains('"**"'));
    expect(File(p.join(app.path, 'madara_kit/motion/README.md')).existsSync(),
        isTrue);
    expect(
        File(p.join(app.path, 'madara_kit/motion/lib/core/motion/motion.dart'))
            .existsSync(),
        isTrue);
    expect(runner.calls, isEmpty); // motion não tem pacotes
  });

  // Um kit ainda "esperando" no repositório real (muda a cada fase).
  final waiting = KitRepository.load(madaraRoot)
      .kits
      .values
      .where((k) => !k.isReleased)
      .map((k) => k.name)
      .firstOrNull;

  test('kit não liberado: código 1 sem criar nada', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['create', waiting!, '--yes'], cwd: app), 1);
    expect(console.errors.toString(), contains('não liberados'));
    expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
  }, skip: waiting == null ? 'todos os kits estão liberados' : false);

  test('create ui gera os 6 kits de UI na ordem de colagem', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['create', 'ui', '--yes'], cwd: app), 0);
    final readme =
        File(p.join(app.path, 'madara_kit/README.md')).readAsStringSync();
    final order = ['colors', 'text', 'button', 'motion', 'card', 'modal']
        .map((k) => readme.indexOf('. `$k`'))
        .toList();
    expect(order, everyElement(greaterThan(0)));
    expect(order.indexOf(order.reduce((a, b) => a < b ? a : b)), 0);
    expect(
        readme.indexOf('. `button`'), greaterThan(readme.indexOf('. `text`')));
    expect(
        readme.indexOf('. `modal`'), greaterThan(readme.indexOf('. `button`')));
  });

  test('tokens de cor e raio vão para os arquivos do colors', () async {
    final app = flutterProject(tempDir());
    expect(
        await madara([
          'create',
          'colors',
          '--yes',
          '--primary',
          '#112233',
          '--radius',
          '12'
        ], cwd: app),
        0);
    final dir = p.join(app.path, 'madara_kit/colors/lib/core/theme');
    expect(File(p.join(dir, 'app_colors.dart')).readAsStringSync(),
        contains('Color(0xFF112233)'));
    expect(File(p.join(dir, 'app_radius.dart')).readAsStringSync(),
        contains('static const double md = 12;'));
  });

  test('create motion com kit existente, sem terminal e sem flag: código 1',
      () async {
    final app = flutterProject(tempDir());
    await madara(['create', 'motion', '--yes'], cwd: app);
    expect(await madara(['create', 'motion'], cwd: app), 1);
    expect(console.errors.toString(), contains('--force'));
  });

  test('--project aponta outro projeto', () async {
    final base = tempDir();
    final app = flutterProject(base);
    expect(
        await madara(['create', 'motion', '--yes', '--project', app.path],
            cwd: base),
        0);
    expect(
        Directory(p.join(app.path, 'madara_kit/motion')).existsSync(), isTrue);
  });

  test('status e deps', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['status'], cwd: app), 0);
    expect(console.output.toString(), contains('Nenhuma madara_kit/'));
    await madara(['create', 'motion', '--yes'], cwd: app);
    expect(await madara(['status'], cwd: app), 0);
    expect(console.output.toString(), contains('motion  madara'));
    expect(await madara(['deps'], cwd: app), 0);
    expect(console.output.toString(), contains('Nenhum pacote pendente'));
  });

  test('kits lista liberados e esperando', () async {
    expect(await madara(['kits'], cwd: madaraRoot), 0);
    expect(
        console.output.toString(),
        allOf(contains('✔ motion'), contains('✔ modal'),
            waiting == null ? anything : contains('esperando (fase')));
  });

  test('--state inválido é erro de uso (64)', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['create', 'motion', '--state', 'riverpod'], cwd: app),
        64);
  });

  test('sem argumentos mostra a ajuda em português', () async {
    expect(await madara([], cwd: madaraRoot), 0);
    expect(console.output.toString(),
        allOf(contains('Comandos:'), contains('Mostra esta ajuda.')));
  });
}
