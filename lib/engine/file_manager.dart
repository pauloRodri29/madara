import 'dart:io';

enum ConflictAction { overwrite, variation, skip }

class FileManager {
  /// Writes [content] to [filePath], prompting on conflict.
  /// Returns the final path used, or null if skipped.
  Future<String?> writeFile(String filePath, String content) async {
    final file = File(filePath);

    if (!file.existsSync()) {
      await _ensureParent(file);
      await file.writeAsString(content);
      return filePath;
    }

    // File exists — ask what to do.
    final action = await _promptConflict(filePath);

    switch (action) {
      case ConflictAction.overwrite:
        await file.writeAsString(content);
        return filePath;

      case ConflictAction.variation:
        final varied = _variationPath(filePath);
        final varFile = File(varied);
        await _ensureParent(varFile);
        await varFile.writeAsString(content);
        return varied;

      case ConflictAction.skip:
        return null;
    }
  }

  /// Creates a directory and all parents silently.
  Future<void> createDir(String path) async {
    await Directory(path).create(recursive: true);
  }

  // ── internal ────────────────────────────────────────────────────────────────

  Future<ConflictAction> _promptConflict(String filePath) async {
    stdout.writeln('');
    stdout.writeln('  ⚠  Arquivo já existe: $filePath');
    stdout.writeln('');
    stdout.writeln('     1) Substituir  — sobrescreve o arquivo existente');
    stdout.writeln('     2) Variação    — cria uma cópia versionada');
    stdout.writeln('     3) Pular       — mantém o arquivo intocado');
    stdout.write('  Escolha [1 | 2 | 3]: ');

    while (true) {
      final input = stdin.readLineSync()?.trim();
      switch (input) {
        case '1':
          return ConflictAction.overwrite;
        case '2':
          return ConflictAction.variation;
        case '3':
          return ConflictAction.skip;
        default:
          stdout.write('  Opção inválida. Escolha [1 | 2 | 3]: ');
      }
    }
  }

  String _variationPath(String original) {
    final file = File(original);
    final dir = file.parent.path;
    final name = file.uri.pathSegments.last;

    final dot = name.lastIndexOf('.');
    final stem = dot >= 0 ? name.substring(0, dot) : name;
    final ext = dot >= 0 ? name.substring(dot) : '';

    for (final suffix in ['_v2', '_v3', '_custom', '_alt']) {
      final candidate = '$dir/$stem$suffix$ext';
      if (!File(candidate).existsSync()) return candidate;
    }

    // Fallback: timestamp suffix.
    final ts = DateTime.now().millisecondsSinceEpoch;
    return '$dir/${stem}_$ts$ext';
  }

  Future<void> _ensureParent(File file) async {
    await file.parent.create(recursive: true);
  }
}
