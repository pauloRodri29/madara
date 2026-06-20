import 'dart:io';

import '../templates/clean_arch_template.dart';
import '../templates/modular_template.dart';
import '../templates/simple_arch_template.dart';
import 'file_manager.dart';
import 'state_management_type.dart';

enum ArchType { simple, clean }

class GeneratorEngine {
  GeneratorEngine({FileManager? fileManager})
      : _fileManager = fileManager ?? FileManager();

  final FileManager _fileManager;

  /// Arquitetura Completa — escreve em {projectRoot}/lib/
  Future<void> generateFullArch({
    required Directory projectRoot,
    required ArchType arch,
    required StateManagementType sm,
  }) async {
    final files =
        arch == ArchType.simple ? simpleArchFiles(sm) : cleanArchFiles(sm);
    final libPath = '${projectRoot.path}/lib';

    var created = 0;
    var skipped = 0;

    for (final (relativePath, content) in files) {
      final fullPath = '$libPath/$relativePath';
      stdout.writeln('  → $relativePath');

      final result = await _fileManager.writeFile(fullPath, content);
      if (result != null) {
        created++;
      } else {
        skipped++;
      }
    }

    stdout.writeln('');
    stdout.writeln(
        '  ✔  Concluído! $created arquivo(s) criado(s), $skipped ignorado(s).');
    stdout.writeln('  📁 Saída: ${projectRoot.path}/lib/');
  }

  /// Setup Modular — escreve apenas os módulos selecionados em {baseDir}/madara_generated/
  Future<void> generateModular({
    required Directory baseDir,
    required List<ModuleType> modules,
  }) async {
    final outputPath = '${baseDir.path}/madara_generated';

    var created = 0;
    var skipped = 0;

    for (final module in modules) {
      stdout.writeln('  📦 ${module.label}');

      for (final (relativePath, content) in module.files) {
        final fullPath = '$outputPath/$relativePath';
        stdout.writeln('     → $relativePath');

        final result = await _fileManager.writeFile(fullPath, content);
        if (result != null) {
          created++;
        } else {
          skipped++;
        }
      }

      stdout.writeln('');
    }

    stdout.writeln(
        '  ✔  Concluído! $created arquivo(s) criado(s), $skipped ignorado(s).');
    stdout.writeln('  📁 Saída: $outputPath/');
  }
}
