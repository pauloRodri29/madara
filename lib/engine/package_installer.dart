import 'dart:io';

import 'package:path/path.dart' as p;

import 'madara_state.dart';
import 'process_runner.dart';
import 'project_detector.dart';

/// Resultado de uma rodada de instalação.
class InstallReport {
  final installed = <String>[];
  final pending = <PendingPackage>[];
  final alreadyInProject = <String>[];
}

/// Adiciona pacotes com `flutter pub add` (ou `fvm flutter`). O que não
/// instalar vira `madara_kit/PACOTE_<nome>.md`. Nunca edita o pubspec à mão.
class PackageInstaller {
  PackageInstaller(this.runner, {bool? isWindows})
      : _isWindows = isWindows ?? Platform.isWindows;

  final ProcessRunner runner;
  final bool _isWindows;

  static File instructionFile(Directory output, String package) =>
      File(p.join(output.path, 'PACOTE_$package.md'));

  Future<InstallReport> install(
    FlutterProject project,
    Iterable<PendingPackage> packages, {
    required bool runInstall,
  }) async {
    final report = InstallReport();
    final output = project.kitOutput;

    for (final pkg in packages) {
      if (project.hasPackage(pkg.name)) {
        report.alreadyInProject.add(pkg.name);
        _clear(output, pkg.name);
        continue;
      }
      if (!runInstall) {
        report.pending.add(pkg);
        _writeInstruction(output, pkg, project);
        continue;
      }

      final (exe, args) = command(project, pkg);
      final r =
          await runner.run(exe, args, workingDirectory: project.root.path);
      if (r.ok) {
        report.installed.add(pkg.name);
        _clear(output, pkg.name);
      } else {
        final error = [r.stderr.trim(), r.stdout.trim()]
            .where((s) => s.isNotEmpty)
            .join('\n');
        final failed = PendingPackage(
          name: pkg.name,
          version: pkg.version,
          dev: pkg.dev,
          kits: pkg.kits,
          error: error.isEmpty ? 'saída ${r.exitCode}' : _trim(error),
        );
        report.pending.add(failed);
        _writeInstruction(output, failed, project);
      }
    }
    return report;
  }

  /// Comando de instalação. No Windows o `flutter` roda pelo `cmd`, que come
  /// o `^`: a versão vai como faixa equivalente (`>=X.Y.Z <X+1.0.0`), que
  /// segue entre aspas.
  (String, List<String>) command(FlutterProject project, PendingPackage pkg) {
    final version = _isWindows ? caretToRange(pkg.version) : pkg.version;
    final args = [
      'pub',
      'add',
      if (pkg.dev) '--dev',
      '${pkg.name}:$version',
    ];
    return project.usesFvm ? ('fvm', ['flutter', ...args]) : ('flutter', args);
  }

  /// Texto do comando para o usuário rodar à mão.
  String displayCommand(FlutterProject project, PendingPackage pkg) {
    final flutter = project.usesFvm ? 'fvm flutter' : 'flutter';
    final dev = pkg.dev ? ' --dev' : '';
    return '$flutter pub add$dev "${pkg.name}:${pkg.version}"';
  }

  static String caretToRange(String version) {
    final m = RegExp(r'^\^(\d+)\.(\d+)\.(\d+)(.*)$').firstMatch(version.trim());
    if (m == null) return version;
    final major = int.parse(m[1]!);
    final minor = int.parse(m[2]!);
    final upper = major > 0
        ? '${major + 1}.0.0'
        : minor > 0
            ? '0.${minor + 1}.0'
            : '0.0.${int.parse(m[3]!) + 1}';
    return '>=${m[1]}.${m[2]}.${m[3]}${m[4]} <$upper';
  }

  void _writeInstruction(
    Directory output,
    PendingPackage pkg,
    FlutterProject project,
  ) {
    output.createSync(recursive: true);
    final section = pkg.dev ? 'dev_dependencies' : 'dependencies';
    final b = StringBuffer()
      ..writeln('# Pacote pendente: ${pkg.name}')
      ..writeln()
      ..writeln('Necessário para: ${pkg.kits.join(', ')}.')
      ..writeln()
      ..writeln('## Instalar')
      ..writeln()
      ..writeln('Na raiz do projeto:')
      ..writeln()
      ..writeln('```')
      ..writeln(displayCommand(project, pkg))
      ..writeln('```')
      ..writeln()
      ..writeln('Ou no `pubspec.yaml`, em `$section:`:')
      ..writeln()
      ..writeln('```yaml')
      ..writeln('$section:')
      ..writeln('  ${pkg.name}: ${pkg.version}')
      ..writeln('```')
      ..writeln()
      ..writeln('Depois rode `madara deps` para conferir: este arquivo é '
          'apagado quando o pacote estiver instalado.');
    if (pkg.error != null) {
      b
        ..writeln()
        ..writeln('## Erro da última tentativa')
        ..writeln()
        ..writeln('```')
        ..writeln(pkg.error)
        ..writeln('```');
    } else {
      b
        ..writeln()
        ..writeln('(Não tentado: `--no-install`.)');
    }
    instructionFile(output, pkg.name).writeAsStringSync(b.toString());
  }

  void _clear(Directory output, String name) {
    final f = instructionFile(output, name);
    if (f.existsSync()) f.deleteSync();
  }

  static String _trim(String s) =>
      s.length > 2000 ? '${s.substring(0, 2000)}\n…' : s;
}
