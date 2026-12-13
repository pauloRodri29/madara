import 'dart:io';

/// Resultado de um processo externo.
class RunResult {
  const RunResult(this.exitCode, this.stdout, this.stderr);

  final int exitCode;
  final String stdout;
  final String stderr;

  bool get ok => exitCode == 0;
}

/// Executor de processos, injetável: os testes não chamam o `flutter` real.
abstract class ProcessRunner {
  Future<RunResult> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  });
}

class SystemProcessRunner implements ProcessRunner {
  @override
  Future<RunResult> run(
    String executable,
    List<String> arguments, {
    required String workingDirectory,
  }) async {
    try {
      final r = await Process.run(
        executable,
        arguments,
        workingDirectory: workingDirectory,
        // `flutter` e `fvm` no Windows são .bat: precisam do shell.
        runInShell: Platform.isWindows,
      );
      return RunResult(r.exitCode, '${r.stdout}', '${r.stderr}');
    } on ProcessException catch (e) {
      return RunResult(127, '', '${e.executable}: ${e.message}');
    }
  }
}
