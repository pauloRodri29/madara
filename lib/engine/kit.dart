import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'kit_hooks.dart';
import 'madara_exception.dart';
import 'state_management.dart';

enum KitStatus {
  released('liberado'),
  waiting('esperando');

  const KitStatus(this.label);
  final String label;
}

/// Pacotes de um kit: `{nome: versão}`.
class PackageSet {
  const PackageSet({this.packages = const {}, this.devPackages = const {}});

  final Map<String, String> packages;
  final Map<String, String> devPackages;

  bool get isEmpty => packages.isEmpty && devPackages.isEmpty;
}

/// Formato do valor de uma flag de token.
enum TokenFormat {
  /// `"#RRGGBB"` vira `0xFFRRGGBB`.
  color,

  /// Número (`--radius 12`).
  number,

  /// Texto livre (`--font Inter`).
  string,
}

/// Onde uma flag é aplicada: troca o valor exato [placeholder] em [file].
class TokenSpec {
  const TokenSpec({
    required this.flag,
    required this.file,
    required this.placeholder,
    required this.format,
  });

  final String flag;

  /// Caminho relativo a `files/` (ex.: `lib/core/theme/app_colors.dart`).
  final String file;
  final String placeholder;
  final TokenFormat format;
}

/// Um kit do repositório do madara (`kits/<nome>/kit.yaml`).
class Kit {
  const Kit({
    required this.name,
    required this.description,
    required this.status,
    required this.phase,
    required this.requires,
    required this.packageSet,
    required this.packagesByState,
    required this.stateVariants,
    required this.tokens,
    required this.dir,
    this.generator,
  });

  final String name;
  final String description;
  final KitStatus status;
  final int? phase;
  final List<String> requires;
  final PackageSet packageSet;
  final Map<StateManagement, PackageSet> packagesByState;
  final bool stateVariants;
  final Map<String, TokenSpec> tokens;
  final Directory dir;

  /// Passo extra de geração (`generator:` no `kit.yaml`; ver `kitHooks`).
  final String? generator;

  bool get isReleased => status == KitStatus.released;

  /// Precisa saber a gerência de estado para ser gerado.
  bool get needsState => stateVariants || packagesByState.isNotEmpty;

  Directory get filesDir => Directory(p.join(dir.path, 'files'));
  File get docFile => File(p.join(dir.path, 'doc.md'));
  Directory variantDir(StateManagement s) =>
      Directory(p.join(dir.path, 'variants', s.name));

  /// Pacotes do kit para a gerência [state] (comuns + os da variante).
  PackageSet packagesFor(StateManagement? state) {
    final extra = state == null ? null : packagesByState[state];
    return PackageSet(
      packages: {...packageSet.packages, ...?extra?.packages},
      devPackages: {...packageSet.devPackages, ...?extra?.devPackages},
    );
  }

  static Kit load(Directory dir) {
    final file = File(p.join(dir.path, 'kit.yaml'));
    final where = p.relative(file.path);
    Never bad(String msg) => throw MadaraException(
          '✗ $where inválido: $msg (erro de desenvolvimento do madara)',
        );

    final Object? yaml;
    try {
      yaml = loadYaml(file.readAsStringSync());
    } on YamlException catch (e) {
      bad(e.message);
    }
    if (yaml is! YamlMap) bad('esperado um mapa');

    final name = yaml['name'];
    if (name is! String || name != p.basename(dir.path)) {
      bad('`name` tem de ser igual ao nome da pasta');
    }

    final statusRaw = yaml['status'] ?? 'waiting';
    final status = switch (statusRaw) {
      'released' => KitStatus.released,
      'waiting' => KitStatus.waiting,
      _ => bad('`status` deve ser released ou waiting'),
    };

    Map<String, String> pkgMap(Object? v, String field) {
      if (v == null) return const {};
      if (v is! YamlMap) bad('`$field` deve ser um mapa {pacote: versão}');
      return {for (final e in v.entries) '${e.key}': '${e.value}'};
    }

    final byState = <StateManagement, PackageSet>{};
    final byStateRaw = yaml['packages_by_state'];
    if (byStateRaw is YamlMap) {
      for (final e in byStateRaw.entries) {
        final s = StateManagement.tryParse('${e.key}') ??
            bad('`packages_by_state` com gerência desconhecida: ${e.key}');
        final v = e.value;
        byState[s] = PackageSet(
          packages: pkgMap(v is YamlMap ? v['packages'] : null, 'packages'),
          devPackages:
              pkgMap(v is YamlMap ? v['dev_packages'] : null, 'dev_packages'),
        );
      }
    } else if (byStateRaw != null) {
      bad('`packages_by_state` deve ser um mapa');
    }

    final tokens = <String, TokenSpec>{};
    final tokensRaw = yaml['tokens'];
    if (tokensRaw is YamlMap) {
      for (final e in tokensRaw.entries) {
        final v = e.value;
        if (v is! YamlMap || v['file'] is! String || v['placeholder'] == null) {
          bad('token `${e.key}` precisa de file e placeholder');
        }
        final format = TokenFormat.values.firstWhere(
          (f) => f.name == (v['format'] ?? 'string'),
          orElse: () => bad('token `${e.key}`: format desconhecido'),
        );
        tokens['${e.key}'] = TokenSpec(
          flag: '${e.key}',
          file: v['file'] as String,
          placeholder: '${v['placeholder']}',
          format: format,
        );
      }
    } else if (tokensRaw != null) {
      bad('`tokens` deve ser um mapa');
    }

    final generator = yaml['generator'];
    if (generator != null &&
        (generator is! String || !kitHooks.containsKey(generator))) {
      bad('`generator` desconhecido: $generator '
          '(conhecidos: ${kitHooks.keys.join(', ')})');
    }

    final requires = yaml['requires'];
    if (requires != null && requires is! YamlList) {
      bad('`requires` deve ser uma lista');
    }

    return Kit(
      name: name,
      description: '${yaml['description'] ?? ''}',
      status: status,
      phase: yaml['phase'] is int ? yaml['phase'] as int : null,
      requires: [...?(requires as YamlList?)?.map((r) => '$r')],
      packageSet: PackageSet(
        packages: pkgMap(yaml['packages'], 'packages'),
        devPackages: pkgMap(yaml['dev_packages'], 'dev_packages'),
      ),
      packagesByState: byState,
      stateVariants: yaml['state_variants'] == true,
      tokens: tokens,
      dir: dir,
      generator: generator as String?,
    );
  }
}
