import '../engine/kit_generator.dart';
import '../engine/state_management.dart';
import '../engine/tokens.dart';
import 'madara_command_runner.dart';

class CreateCommand extends MadaraCommand {
  CreateCommand(super.ctx) {
    argParser
      ..addOption(
        'state',
        allowed: StateManagement.values.map((s) => s.name),
        help: 'Gerência de estado dos kits que têm variantes. '
            'Sem a flag, sugere pelo pubspec e pede confirmação.',
      )
      ..addOption('project',
          help: 'Projeto Flutter alvo. Sem a flag, usa a pasta atual.',
          valueHelp: 'caminho')
      ..addOption('langs',
          help: 'Idiomas do kit i18n; o primeiro é o padrão.',
          valueHelp: 'pt-BR,en-US');
    for (final color in tokenFlags.where((t) => t != 'font' && t != 'radius')) {
      argParser.addOption(color,
          help: 'Cor $color do kit colors.', valueHelp: '#RRGGBB');
    }
    argParser
      ..addOption('font',
          help: 'Família de fonte do kit font.', valueHelp: 'família')
      ..addOption('radius',
          help: 'Raio base do kit colors (AppRadius).', valueHelp: 'n')
      ..addFlag('install',
          defaultsTo: true,
          help: 'Tenta "flutter pub add" para os pacotes dos kits. '
              'Com --no-install só gera os PACOTE_<nome>.md.')
      ..addFlag('force',
          negatable: false,
          help: 'Substitui kits que já estão na madara_kit/ sem perguntar.')
      ..addFlag('yes',
          abbr: 'y',
          negatable: false,
          help: 'Aceita o padrão de toda pergunta (kit já gerado: pula).');
  }

  @override
  String get name => 'create';

  @override
  String get description =>
      'Gera kits na pasta madara_kit/ do projeto, com as dependências entre eles.';

  @override
  String get arguments => '<kits…> [opções]  |  feature <nome> [opções]';

  @override
  String get usageFooter => 'Exemplos:\n'
      '  madara create motion\n'
      '  madara create motion --yes --no-install\n'
      '  madara create i18n theme font --state none --langs pt-BR,en-US --font Inter\n'
      '  madara create motion --project C:\\caminho\\do\\seu_app\n'
      '  madara create arch --state none\n'
      '  madara create feature pedidos   (feature nova no padrão do arch)';

  @override
  Future<int> run() async {
    final r = argResults!;
    String? feature;
    if (r.rest.isNotEmpty && r.rest.first == 'feature') {
      if (r.rest.length != 2) {
        usageException(
            'Informe um nome (e só ele): madara create feature <nome>');
      }
      feature = r.rest[1];
    }
    final repo = await ctx.repo();
    await KitGenerator(
      repo: repo,
      console: ctx.console,
      runner: ctx.processRunner,
      cwd: ctx.cwd,
    ).create(CreateOptions(
      kits: feature == null ? r.rest : const [],
      state: StateManagement.tryParse(r['state'] as String?),
      projectPath: r['project'] as String?,
      langs: (r['langs'] as String?)
          ?.split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      tokens: {
        for (final t in tokenFlags)
          if (r[t] != null) t: r[t] as String,
      },
      install: r['install'] as bool,
      force: r['force'] as bool,
      yes: r['yes'] as bool,
      feature: feature,
    ));
    return 0;
  }
}
