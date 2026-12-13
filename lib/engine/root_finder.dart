import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Resultado da verificação de uma pasta.
class RootCheck {
  const RootCheck._({
    required this.isFlutterProject,
    this.name,
    this.dependencies = const {},
    this.devDependencies = const {},
  });

  final bool isFlutterProject;
  final String? name;
  final Set<String> dependencies;
  final Set<String> devDependencies;
}

/// Verifica se **uma** pasta é a raiz de um projeto Flutter.
///
/// Não sobe pastas: o projeto é sempre a pasta indicada (`--project`) ou a
/// pasta atual. Válido = tem `pubspec.yaml` legível com
/// `dependencies: flutter: sdk: flutter`. Só ter `pubspec.yaml` não basta
/// (o próprio madara tem um).
class RootFinder {
  static RootCheck check(Directory dir) {
    const invalid = RootCheck._(isFlutterProject: false);

    final pubspec = File(p.join(dir.path, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return invalid;

    final Object? yaml;
    try {
      yaml = loadYaml(pubspec.readAsStringSync());
    } on YamlException {
      return invalid;
    }
    if (yaml is! YamlMap) return invalid;

    final deps = yaml['dependencies'];
    final flutter = deps is YamlMap ? deps['flutter'] : null;
    if (flutter is! YamlMap || flutter['sdk'] != 'flutter') return invalid;

    final devDeps = yaml['dev_dependencies'];
    return RootCheck._(
      isFlutterProject: true,
      name: yaml['name']?.toString(),
      dependencies: {...(deps as YamlMap).keys.map((k) => '$k')},
      devDependencies:
          devDeps is YamlMap ? {...devDeps.keys.map((k) => '$k')} : {},
    );
  }
}
