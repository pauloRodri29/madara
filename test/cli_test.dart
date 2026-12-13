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
    expect(File(p.join(app.path, 'madara_kit/motion/README.md')).existsSync(),
        isTrue);
    expect(
        File(p.join(app.path, 'madara_kit/motion/lib/core/motion/motion.dart'))
            .existsSync(),
        isTrue);
    expect(runner.calls, isEmpty); // motion não tem pacotes
  });

  test('create button (não liberado): código 1 sem criar nada', () async {
    final app = flutterProject(tempDir());
    expect(await madara(['create', 'button', '--yes'], cwd: app), 1);
    expect(console.errors.toString(), contains('não liberados'));
    expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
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
    expect(console.output.toString(),
        allOf(contains('✔ motion'), contains('esperando (fase 6)')));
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
