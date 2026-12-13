import '../engine/kit_generator.dart';
import '../engine/madara_state.dart';
import '../engine/package_installer.dart';
import '../engine/project_detector.dart';
import 'madara_command_runner.dart';

class DepsCommand extends MadaraCommand {
  DepsCommand(super.ctx) {
    argParser.addOption('project',
        help: 'Projeto Flutter alvo. Sem a flag, usa a pasta atual.',
        valueHelp: 'caminho');
  }

  @override
  String get name => 'deps';

  @override
  String get description =>
      'Tenta instalar de novo os pacotes pendentes e apaga o PACOTE_<nome>.md de cada um que instalar.';

  @override
  Future<int> run() async {
    final project = ProjectDetector()
        .detect(projectPath: argResults!['project'] as String?, cwd: ctx.cwd);
    final c = ctx.console;
    c.out('Projeto: ${project.name} (${project.root.path})');

    final output = project.kitOutput;
    final state = MadaraState.load(output);
    if (state.pending.isEmpty) {
      c.out('Nenhum pacote pendente.');
      return 0;
    }

    final report = await PackageInstaller(ctx.processRunner).install(
      project,
      state.pending.values.toList(),
      runInstall: true,
    );
    for (final name in [...report.installed, ...report.alreadyInProject]) {
      state.pending.remove(name);
    }
    for (final pkg in report.pending) {
      state.pending[pkg.name] = pkg;
    }
    state.save(output);
    KitGenerator(repo: await ctx.repo(), console: c)
        .writeGeneralReadme(project, state);

    if (report.installed.isNotEmpty) {
      c.out('✔ Instalados: ${report.installed.join(', ')}');
    }
    if (report.alreadyInProject.isNotEmpty) {
      c.out('✔ Já estavam no pubspec: ${report.alreadyInProject.join(', ')}');
    }
    if (report.pending.isEmpty) return 0;
    c.out('✗ Ainda pendentes: ${report.pending.map((p) => p.name).join(', ')} '
        '(veja madara_kit/PACOTE_<nome>.md)');
    return 1;
  }
}
