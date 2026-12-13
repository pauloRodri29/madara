import 'dart:io';

import 'madara_exception.dart';

/// Entrada e saída do terminal, abstraídas para os testes.
abstract class Console {
  void out([String line = '']);
  void err(String line);

  /// `false` quando não há um terminal para responder perguntas (CI, pipe).
  bool get hasTerminal;

  /// Lê uma linha; `null` quando a entrada acabou.
  String? readLine();

  void write(String text);
}

class StdConsole implements Console {
  @override
  void out([String line = '']) => stdout.writeln(line);

  @override
  void err(String line) => stderr.writeln(line);

  @override
  void write(String text) => stdout.write(text);

  @override
  bool get hasTerminal => stdin.hasTerminal;

  /// Alguns shells no Windows (Git Bash/mintty) dizem que há terminal mas
  /// falham ao ler: tratado como "sem entrada".
  @override
  String? readLine() {
    try {
      return stdin.readLineSync();
    } on StdinException {
      return null;
    }
  }
}

/// Faz perguntas respeitando `--yes` e a ausência de terminal.
///
/// - Com `--yes`: devolve o padrão sem perguntar.
/// - Sem terminal: erro com código 1 dizendo qual flag usar. Nunca espera
///   entrada que não vai chegar.
class Prompter {
  Prompter(this.console, {this.yes = false});

  final Console console;
  final bool yes;

  /// Pergunta com opções curtas (`{'s': 'substituir', 'p': 'pular'}`).
  String choose(
    String question,
    Map<String, String> options, {
    required String defaultKey,
    required String flagHint,
  }) {
    if (yes) return defaultKey;
    _requireTerminal(question, flagHint);

    final labels = options.entries
        .map((e) => e.key == defaultKey
            ? '${e.key.toUpperCase()}=${e.value}'
            : '${e.key}=${e.value}')
        .join(', ');
    while (true) {
      console.write('? $question [$labels]: ');
      final input = console.readLine();
      if (input == null) {
        console.out();
        _noInput(question, flagHint);
      }
      final answer = input.trim().toLowerCase();
      if (answer.isEmpty) return defaultKey;
      if (options.containsKey(answer)) return answer;
      console.out('  Opção inválida.');
    }
  }

  /// Pergunta aberta; resposta vazia = [defaultValue].
  String ask(
    String question, {
    required String defaultValue,
    required String flagHint,
  }) {
    if (yes) return defaultValue;
    _requireTerminal(question, flagHint);
    console.write('? $question [padrão: $defaultValue]: ');
    final input = console.readLine();
    if (input == null) {
      console.out();
      _noInput(question, flagHint);
    }
    final answer = input.trim();
    return answer.isEmpty ? defaultValue : answer;
  }

  void _requireTerminal(String question, String flagHint) {
    if (!console.hasTerminal) _noInput(question, flagHint);
  }

  Never _noInput(String question, String flagHint) {
    throw MadaraException(
      '✗ Sem terminal interativo para responder: "$question"\n'
      '  Use $flagHint.',
    );
  }
}
