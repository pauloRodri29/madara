import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../engine/console.dart';
import '../engine/kit_repository.dart';
import '../engine/madara_exception.dart';
import '../engine/process_runner.dart';
import 'create_command.dart';
import 'deps_command.dart';
import 'i18n_command.dart';
import 'kits_command.dart';
import 'status_command.dart';

/// Dependências compartilhadas pelos comandos (trocadas nos testes).
class MadaraContext {
  MadaraContext({
    required this.console,
    required this.processRunner,
    required Future<KitRepository> Function() loadRepo,
    this.cwd,
  }) : _loadRepo = loadRepo;

  factory MadaraContext.system() => MadaraContext(
        console: StdConsole(),
        processRunner: SystemProcessRunner(),
        loadRepo: () async =>
            KitRepository.load(await KitsLocator.madaraHome()),
      );

  final Console console;
  final ProcessRunner processRunner;
  final Directory? cwd;
  final Future<KitRepository> Function() _loadRepo;
  KitRepository? _repo;

  Future<KitRepository> repo() async => _repo ??= await _loadRepo();
}

/// Base dos comandos: ajuda em português.
abstract class MadaraCommand extends Command<int> {
  MadaraCommand(this.ctx);

  final MadaraContext ctx;

  /// Texto depois de `madara <comando>` no uso (ex.: `<kits…> [opções]`).
  String get arguments => '[opções]';

  @override
  String get invocation => 'madara $name $arguments';

  @override
  String get usage {
    final b = StringBuffer()
      ..writeln(description)
      ..writeln()
      ..writeln('Uso: $invocation')
      ..writeln()
      ..writeln('Opções:')
      ..writeln(translateHelp(argParser.usage));
    if (usageFooter != null) {
      b
        ..writeln()
        ..writeln(usageFooter);
    }
    return b.toString().trimRight();
  }

  @override
  void printUsage() => ctx.console.out(usage);

  /// Erros de uso com a ajuda em português.
  @override
  Never usageException(String message) => throw UsageException(
      message.replaceFirstMapped(RegExp(r'^Missing subcommand for "(.+)"\.$'),
          (m) => 'Falta o subcomando de "${m[1]}".'),
      usage);
}

class MadaraCommandRunner extends CommandRunner<int> {
  MadaraCommandRunner(this.ctx)
      : super('madara', 'Gera kits Flutter prontos para copiar e colar.') {
    argParser.addFlag('version',
        negatable: false, help: 'Mostra a versão do madara.');
    addCommand(CreateCommand(ctx));
    addCommand(KitsCommand(ctx));
    addCommand(StatusCommand(ctx));
    addCommand(DepsCommand(ctx));
    addCommand(I18nCommand(ctx));
  }

  final MadaraContext ctx;

  @override
  String get invocation => 'madara <comando> [argumentos]';

  @override
  String get usage {
    final width = commands.keys.fold(0, (w, n) => n.length > w ? n.length : w);
    final cmds = commands.entries
        .where((e) => !e.value.hidden && e.key == e.value.name)
        .map((e) => '  ${e.key.padRight(width)}   ${e.value.summary}')
        .join('\n');
    return '''
$description

Uso: $invocation

Comandos:
$cmds
  ${'help'.padRight(width)}   Mostra a ajuda de um comando (madara help create)

Opções globais:
${translateHelp(argParser.usage)}

Exemplos:
  madara create motion
  madara create motion --project C:\\caminho\\do\\seu_app
  madara kits

O madara roda na raiz de um projeto Flutter (a pasta atual ou --project) e
gera a pasta madara_kit/ para você copiar e colar. Nunca escreve na lib/.''';
  }

  @override
  void printUsage() => ctx.console.out(usage);

  /// Roda e devolve o código de saída. Erros esperados viram mensagem.
  Future<int> execute(List<String> args) async {
    try {
      final results = parse(args);
      if (results['version'] == true) {
        ctx.console.out('madara ${(await ctx.repo()).version}');
        return 0;
      }
      return await runCommand(results) ?? 0;
    } on UsageException catch (e) {
      ctx.console.err('✗ ${e.message}\n');
      ctx.console.err(e.usage);
      return 64;
    } on MadaraException catch (e) {
      ctx.console.err(e.message);
      return e.exitCode;
    }
  }

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    if (topLevelResults.command == null &&
        topLevelResults.rest.isEmpty &&
        topLevelResults['help'] != true) {
      printUsage();
      return 0;
    }
    return super.runCommand(topLevelResults);
  }
}

/// O pacote `args` cria a flag `--help` com texto em inglês.
String translateHelp(String usage) => usage
    .replaceAll('Print this usage information.', 'Mostra esta ajuda.')
    .replaceAll('(defaults to on)', '(padrão: ligado)')
    .replaceAll('(defaults to "', '(padrão: "');
