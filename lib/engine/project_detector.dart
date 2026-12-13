import 'dart:io';

import 'package:path/path.dart' as p;

import 'madara_exception.dart';
import 'root_finder.dart';

/// Projeto Flutter validado onde a `madara_kit/` será gerada.
class FlutterProject {
  const FlutterProject({
    required this.root,
    required this.name,
    required this.dependencies,
    required this.devDependencies,
  });

  final Directory root;
  final String name;
  final Set<String> dependencies;
  final Set<String> devDependencies;

  /// Projeto com fvm (`.fvmrc` ou `.fvm/`): os pacotes são adicionados com
  /// `fvm flutter`, para não usar outra versão do SDK.
  bool get usesFvm =>
      File(p.join(root.path, '.fvmrc')).existsSync() ||
      Directory(p.join(root.path, '.fvm')).existsSync();

  bool hasPackage(String name) =>
      dependencies.contains(name) || devDependencies.contains(name);

  Directory get kitOutput => Directory(p.join(root.path, 'madara_kit'));
}

class ProjectDetector {
  /// O projeto é [projectPath] (`--project`) ou, sem ele, [cwd] (a pasta
  /// atual). Não sobe pastas. Inválido: [MadaraException] com a orientação.
  FlutterProject detect({String? projectPath, Directory? cwd}) {
    final dir = Directory(p.normalize(p.absolute(
      projectPath ?? (cwd ?? Directory.current).path,
    )));

    final check = RootFinder.check(dir);
    if (!check.isFlutterProject) {
      throw MadaraException(
          _notFlutter(dir.path, viaFlag: projectPath != null));
    }
    return FlutterProject(
      root: dir,
      name: check.name ?? p.basename(dir.path),
      dependencies: check.dependencies,
      devDependencies: check.devDependencies,
    );
  }

  static String _notFlutter(String path, {required bool viaFlag}) {
    final sep = Platform.pathSeparator;
    final example = 'C:${sep}caminho${sep}do${sep}seu_app';
    return '''
✗ $path não é um projeto Flutter (sem pubspec.yaml com flutter sdk).
  O madara gera a madara_kit/ na raiz de um projeto Flutter, para conferir pacotes e arquivos.
${viaFlag ? '' : '  (o madara usa a pasta atual; não procura nas pastas acima)\n'}
  Faça assim:
    cd $example
    madara create motion

  ou indique o projeto:
    madara create motion --project $example''';
  }
}
