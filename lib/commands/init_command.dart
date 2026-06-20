import 'dart:io';

import '../engine/base_project_creator.dart';
import '../engine/generator_engine.dart';
import '../engine/project_detector.dart';
import '../engine/state_management_type.dart';
import '../templates/modular_template.dart';

enum _GenType { fullArchitecture, modularSetup }

class InitCommand {
  Future<void> run() async {
    _header();

    final genType = _askGenType();
    stdout.writeln('');

    switch (genType) {
      case _GenType.fullArchitecture:
        await _runFullArchitecture();
      case _GenType.modularSetup:
        await _runModularSetup();
    }
  }

  // ── Arquitetura Completa ────────────────────────────────────────────────────

  Future<void> _runFullArchitecture() async {
    final detection = ProjectDetector().detect();

    Directory projectRoot;

    if (detection.found) {
      projectRoot = detection.root!;
      stdout.writeln('  ✔  Projeto Flutter detectado:');
      stdout.writeln('     ${projectRoot.path}');
    } else {
      stdout.writeln('  ✖  Nenhum projeto Flutter detectado neste diretório.');
      stdout.writeln('');

      if (!_askYesNo('  Deseja criar uma estrutura base Flutter aqui?')) {
        stdout.writeln('  Cancelado.');
        return;
      }

      projectRoot = Directory.current;
      await BaseProjectCreator().create(projectRoot);
    }

    stdout.writeln('');
    final arch = _askArchType();
    stdout.writeln('');
    final sm = _askStateManagement();
    stdout.writeln('');

    stdout.writeln(
      '  Gerando Arquitetura ${arch == ArchType.simple ? 'Simples' : 'Clean'} com ${sm.label}...',
    );
    stdout.writeln('');

    await GeneratorEngine()
        .generateFullArch(projectRoot: projectRoot, arch: arch, sm: sm);
  }

  // ── Setup Modular ───────────────────────────────────────────────────────────

  Future<void> _runModularSetup() async {
    final detection = ProjectDetector().detect();
    final baseDir = detection.found ? detection.root! : Directory.current;

    if (detection.found) {
      stdout.writeln('  ✔  Projeto Flutter detectado:');
      stdout.writeln('     ${baseDir.path}');
      stdout.writeln('');
    }

    final modules = _askModules();
    if (modules.isEmpty) {
      stdout.writeln('  Nenhum módulo selecionado. Cancelado.');
      return;
    }

    stdout.writeln('');
    stdout.writeln('  Gerando ${modules.length} módulo(s) em madara_generated/...');
    stdout.writeln('');

    await GeneratorEngine().generateModular(baseDir: baseDir, modules: modules);
  }

  // ── Prompts ─────────────────────────────────────────────────────────────────

  void _header() {
    stdout.writeln('');
    stdout.writeln('╔═══════════════════════════════════════════════╗');
    stdout.writeln('║   madara — Gerador de Estrutura Base Flutter  ║');
    stdout.writeln('╚═══════════════════════════════════════════════╝');
    stdout.writeln('');
  }

  _GenType _askGenType() {
    stdout.writeln('  O que você deseja gerar?');
    stdout.writeln('');
    stdout.writeln('     1) Arquitetura Completa  — estrutura completa do projeto Flutter');
    stdout.writeln('     2) Setup Modular         — gerar apenas módulos de configuração');
    stdout.write('  Escolha [1 ou 2]: ');

    while (true) {
      final input = stdin.readLineSync()?.trim();
      switch (input) {
        case '1':
          return _GenType.fullArchitecture;
        case '2':
          return _GenType.modularSetup;
        default:
          stdout.write('  Inválido. Escolha [1 ou 2]: ');
      }
    }
  }

  ArchType _askArchType() {
    stdout.writeln('  Escolha o tipo de arquitetura:');
    stdout.writeln('');
    stdout.writeln('     1) Arquitetura Simples');
    stdout.writeln('     2) Clean Architecture');
    stdout.write('  Escolha [1 ou 2]: ');

    while (true) {
      final input = stdin.readLineSync()?.trim();
      switch (input) {
        case '1':
          return ArchType.simple;
        case '2':
          return ArchType.clean;
        default:
          stdout.write('  Inválido. Escolha [1 ou 2]: ');
      }
    }
  }

  StateManagementType _askStateManagement() {
    final all = StateManagementType.values;
    stdout.writeln('  Escolha o gerenciador de estado:');
    stdout.writeln('');
    for (final sm in all) {
      stdout.writeln('     ${sm.number}) ${sm.label}');
    }
    stdout.write('  Escolha [1-${all.length}]: ');

    while (true) {
      final n = int.tryParse(stdin.readLineSync()?.trim() ?? '');
      if (n != null && n >= 1 && n <= all.length) return all[n - 1];
      stdout.write('  Inválido. Escolha [1-${all.length}]: ');
    }
  }

  List<ModuleType> _askModules() {
    final all = ModuleType.values;

    stdout.writeln('  Selecione os módulos (separados por vírgula, ex: 1,3,5):');
    stdout.writeln('');
    for (final m in all) {
      stdout.writeln('     ${m.number}) ${m.label}');
    }
    stdout.writeln('');
    stdout.write('  Módulos: ');

    while (true) {
      final input = stdin.readLineSync()?.trim() ?? '';

      if (input.isEmpty) {
        stdout.write('  Nenhuma entrada. Digite números de 1 a ${all.length}: ');
        continue;
      }

      final selected = <ModuleType>[];
      var valid = true;

      for (final part in input.split(',')) {
        final n = int.tryParse(part.trim());
        if (n == null || n < 1 || n > all.length) {
          valid = false;
          break;
        }
        final module = all[n - 1];
        if (!selected.contains(module)) selected.add(module);
      }

      if (!valid) {
        stdout.write(
            '  Inválido. Digite números de 1 a ${all.length} (ex: 1,3,5): ');
        continue;
      }

      return selected;
    }
  }

  bool _askYesNo(String question) {
    stdout.writeln(question);
    stdout.writeln('');
    stdout.writeln('     1) Sim');
    stdout.writeln('     2) Não');
    stdout.write('  Escolha [1 ou 2]: ');

    while (true) {
      final input = stdin.readLineSync()?.trim();
      switch (input) {
        case '1':
          return true;
        case '2':
          return false;
        default:
          stdout.write('  Inválido. Escolha [1 ou 2]: ');
      }
    }
  }
}
