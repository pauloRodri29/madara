import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'kit.dart';
import 'madara_exception.dart';

/// Acha a pasta do repositório do madara (a que tem `kits/`) em execução.
///
/// Com `dart pub global activate` o script roda de um snapshot em
/// `.dart_tool/pub/bin/`, então `Platform.script` não serve. O
/// `package:madara/` aponta para `<repo>/lib/`; a raiz é a pasta acima.
/// Funciona com `--source path` e `--source git` (o checkout no pub cache tem
/// o repositório inteiro). `MADARA_HOME` sobrescreve (testes, depuração).
class KitsLocator {
  static Future<Directory> madaraHome() async {
    final override = Platform.environment['MADARA_HOME'];
    if (override != null && override.isNotEmpty) return Directory(override);

    final lib = await Isolate.resolvePackageUri(Uri.parse('package:madara/'));
    if (lib == null) {
      throw const MadaraException(
        '✗ Não foi possível localizar a instalação do madara (package:madara/).',
      );
    }
    return Directory(p.dirname(p.fromUri(lib)));
  }
}

/// Os kits do repositório do madara, a versão e os atalhos (`ui`).
class KitRepository {
  KitRepository._(this.home, this.version, this.kits, this.aliases);

  final Directory home;
  final String version;
  final Map<String, Kit> kits;
  final Map<String, List<String>> aliases;

  static KitRepository load(Directory home) {
    final kitsDir = Directory(p.join(home.path, 'kits'));
    if (!kitsDir.existsSync()) {
      throw MadaraException(
        '✗ Pasta de kits não encontrada em ${kitsDir.path}.',
      );
    }

    final kits = <String, Kit>{};
    final dirs = kitsDir.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final dir in dirs) {
      if (File(p.join(dir.path, 'kit.yaml')).existsSync()) {
        final kit = Kit.load(dir);
        kits[kit.name] = kit;
      }
    }

    final aliases = <String, List<String>>{};
    final aliasFile = File(p.join(kitsDir.path, 'aliases.yaml'));
    if (aliasFile.existsSync()) {
      final yaml = loadYaml(aliasFile.readAsStringSync());
      if (yaml is YamlMap) {
        for (final e in yaml.entries) {
          aliases['${e.key}'] = [...(e.value as YamlList).map((v) => '$v')];
        }
      }
    }

    return KitRepository._(home, _readVersion(home), kits, aliases);
  }

  static String _readVersion(Directory home) {
    final pubspec = File(p.join(home.path, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return 'desconhecida';
    final yaml = loadYaml(pubspec.readAsStringSync());
    return yaml is YamlMap
        ? '${yaml['version'] ?? 'desconhecida'}'
        : 'desconhecida';
  }

  List<Kit> get released =>
      kits.values.where((k) => k.isReleased).toList(growable: false);
}
