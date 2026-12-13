import 'dart:io';

import 'package:path/path.dart' as p;

import '../engine/madara_state.dart';
import '../engine/project_detector.dart';
import '../engine/state_management.dart';
import 'madara_command_runner.dart';

class StatusCommand extends MadaraCommand {
  StatusCommand(super.ctx) {
    argParser.addOption('project',
        help: 'Projeto Flutter alvo. Sem a flag, usa a pasta atual.',
        valueHelp: 'caminho');
  }

  @override
  String get name => 'status';

  @override
  String get description =>
      'Mostra o que está na madara_kit/: kits, versão de origem e pacotes pendentes.';

  @override
  Future<int> run() async {
    final project = ProjectDetector()
        .detect(projectPath: argResults!['project'] as String?, cwd: ctx.cwd);
    final c = ctx.console;
    c.out('Projeto: ${project.name} (${project.root.path})');

    final output = project.kitOutput;
    if (!output.existsSync()) {
      c.out(
          'Nenhuma madara_kit/ neste projeto. Gere com: madara create <kits…>');
      return 0;
    }
    final state = MadaraState.load(output);

    c.out();
    if (state.kits.isEmpty) {
      c.out('Kits: nenhum');
    } else {
      c.out('Kits:');
      for (final k in state.kits.values) {
        final present = Directory(p.join(output.path, k.name)).existsSync();
        c.out(
            '  ${k.name}  madara ${k.madaraVersion}, gerado em ${k.generatedAt}'
            '${present ? '' : '  (pasta apagada)'}');
      }
    }
    if (state.state != null) {
      c.out('Gerência de estado: '
          '${StateManagement.tryParse(state.state)?.label ?? state.state}');
    }
    if (state.pending.isEmpty) {
      c.out('Pacotes pendentes: nenhum');
    } else {
      c.out('Pacotes pendentes (tente de novo com madara deps):');
      for (final pkg in state.pending.values) {
        c.out(
            '  ${pkg.spec}${pkg.dev ? ' (dev)' : ''}  para ${pkg.kits.join(', ')}');
      }
    }
    return 0;
  }
}
