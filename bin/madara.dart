import 'dart:io';

import 'package:madara/commands/init_command.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == 'help' || args.first == '--help') {
    _printHelp();
    return;
  }

  switch (args.first) {
    case 'init':
      await InitCommand().run();
    default:
      stdout.writeln('Comando desconhecido: "${args.first}"');
      _printHelp();
  }
}

void _printHelp() {
  stdout.writeln('''
╔══════════════════════════════════════════╗
║   madara — Gerador de Estrutura Flutter ║
╚══════════════════════════════════════════╝

Uso:
  madara <comando>

Comandos:
  init    Detecta o projeto Flutter e gera a estrutura de arquitetura
  help    Exibe esta mensagem de ajuda

Exemplos:
  madara init
''');
}
