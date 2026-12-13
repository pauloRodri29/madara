import 'package:madara/engine/madara_state.dart';
import 'package:madara/engine/package_installer.dart';
import 'package:madara/engine/project_detector.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('caretToRange converte ^ para faixa equivalente', () {
    expect(PackageInstaller.caretToRange('^3.0.7'), '>=3.0.7 <4.0.0');
    expect(PackageInstaller.caretToRange('^0.20.1'), '>=0.20.1 <0.21.0');
    expect(PackageInstaller.caretToRange('^0.0.3'), '>=0.0.3 <0.0.4');
    expect(PackageInstaller.caretToRange('any'), 'any');
  });

  const pkg = PendingPackage(
      name: 'intl', version: '^0.20.0', dev: false, kits: ['ui']);
  const devPkg = PendingPackage(
      name: 'build_runner', version: '^2.4.0', dev: true, kits: ['x']);

  test('comando: flutter no Linux/macOS mantém o ^; no Windows usa faixa', () {
    final project = ProjectDetector().detect(cwd: flutterProject(tempDir()));
    final (exe, args) =
        PackageInstaller(FakeRunner(), isWindows: false).command(project, pkg);
    expect(exe, 'flutter');
    expect(args, ['pub', 'add', 'intl:^0.20.0']);
    final (_, winArgs) = PackageInstaller(FakeRunner(), isWindows: true)
        .command(project, devPkg);
    expect(winArgs, ['pub', 'add', '--dev', 'build_runner:>=2.4.0 <3.0.0']);
  });

  test('comando: fvm flutter quando o projeto usa fvm', () {
    final app = flutterProject(tempDir());
    writeFile(app, '.fvm/fvm_config.json', '{}');
    final project = ProjectDetector().detect(cwd: app);
    final (exe, args) =
        PackageInstaller(FakeRunner(), isWindows: false).command(project, pkg);
    expect(exe, 'fvm');
    expect(args.first, 'flutter');
  });

  test('instalado apaga o PACOTE_<nome>.md antigo', () async {
    final app = flutterProject(tempDir());
    final project = ProjectDetector().detect(cwd: app);
    final installer = PackageInstaller(FakeRunner(failing: {'intl'}));

    var report = await installer.install(project, [pkg], runInstall: true);
    expect(report.pending.single.error, 'sem internet');
    expect(
        PackageInstaller.instructionFile(project.kitOutput, 'intl')
            .existsSync(),
        isTrue);

    report = await PackageInstaller(FakeRunner())
        .install(project, [pkg], runInstall: true);
    expect(report.installed, ['intl']);
    expect(
        PackageInstaller.instructionFile(project.kitOutput, 'intl')
            .existsSync(),
        isFalse);
  });

  test('pacote já no pubspec não é instalado', () async {
    final app = flutterProject(tempDir(), extraDeps: '  intl: any\n');
    final runner = FakeRunner();
    final report = await PackageInstaller(runner)
        .install(ProjectDetector().detect(cwd: app), [pkg], runInstall: true);
    expect(report.alreadyInProject, ['intl']);
    expect(runner.calls, isEmpty);
  });
}
