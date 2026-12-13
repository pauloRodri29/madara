import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Um kit gerado na `madara_kit/`.
class GeneratedKit {
  const GeneratedKit({
    required this.name,
    required this.madaraVersion,
    required this.generatedAt,
  });

  final String name;
  final String madaraVersion;
  final String generatedAt;
}

/// Pacote que não foi instalado (tem um `PACOTE_<nome>.md`).
class PendingPackage {
  const PendingPackage({
    required this.name,
    required this.version,
    required this.dev,
    required this.kits,
    this.error,
  });

  final String name;
  final String version;
  final bool dev;
  final List<String> kits;
  final String? error;

  String get spec => '$name:$version';
}

/// Conteúdo de `madara_kit/madara.yaml`.
class MadaraState {
  MadaraState({
    this.madaraVersion,
    this.state,
    Map<String, GeneratedKit>? kits,
    Map<String, PendingPackage>? pending,
    this.gitignoreDeclined = false,
  })  : kits = kits ?? {},
        pending = pending ?? {};

  String? madaraVersion;

  /// Gerência de estado (`mobx`, `getx`, `none`) ou null se nenhum kit pediu.
  String? state;
  final Map<String, GeneratedKit> kits;
  final Map<String, PendingPackage> pending;

  /// O usuário já respondeu "não" para adicionar `madara_kit/` ao `.gitignore`.
  bool gitignoreDeclined;

  static File fileIn(Directory output) =>
      File(p.join(output.path, 'madara.yaml'));

  static MadaraState load(Directory output) {
    final file = fileIn(output);
    if (!file.existsSync()) return MadaraState();
    final Object? yaml;
    try {
      yaml = loadYaml(file.readAsStringSync());
    } on YamlException {
      return MadaraState();
    }
    if (yaml is! YamlMap) return MadaraState();

    final kits = <String, GeneratedKit>{};
    final kitsRaw = yaml['kits'];
    if (kitsRaw is YamlMap) {
      for (final e in kitsRaw.entries) {
        final v = e.value is YamlMap ? e.value as YamlMap : YamlMap();
        kits['${e.key}'] = GeneratedKit(
          name: '${e.key}',
          madaraVersion: '${v['madara'] ?? '?'}',
          generatedAt: '${v['generated_at'] ?? '?'}',
        );
      }
    }

    final pending = <String, PendingPackage>{};
    final pendingRaw = yaml['pending_packages'];
    if (pendingRaw is YamlMap) {
      for (final e in pendingRaw.entries) {
        final v = e.value is YamlMap ? e.value as YamlMap : YamlMap();
        pending['${e.key}'] = PendingPackage(
          name: '${e.key}',
          version: '${v['version'] ?? 'any'}',
          dev: v['dev'] == true,
          kits: [...?(v['kits'] as YamlList?)?.map((k) => '$k')],
          error: v['error'] as String?,
        );
      }
    }

    return MadaraState(
      madaraVersion: yaml['madara'] as String?,
      state: yaml['state'] as String?,
      kits: kits,
      pending: pending,
      gitignoreDeclined: yaml['gitignore_declined'] == true,
    );
  }

  void save(Directory output) {
    // Strings em JSON são escalares YAML válidos (entre aspas duplas).
    String q(String? s) => s == null ? 'null' : jsonEncode(s);

    final b = StringBuffer()
      ..writeln('# Gerado pelo madara. Não edite: é refeito a cada comando.')
      ..writeln('madara: ${q(madaraVersion)}')
      ..writeln('state: ${q(state)}')
      ..writeln('gitignore_declined: $gitignoreDeclined');

    b.writeln(kits.isEmpty ? 'kits: {}' : 'kits:');
    for (final k in kits.values) {
      b
        ..writeln('  ${k.name}:')
        ..writeln('    madara: ${q(k.madaraVersion)}')
        ..writeln('    generated_at: ${q(k.generatedAt)}');
    }

    b.writeln(pending.isEmpty ? 'pending_packages: {}' : 'pending_packages:');
    for (final pkg in pending.values) {
      b
        ..writeln('  ${pkg.name}:')
        ..writeln('    version: ${q(pkg.version)}')
        ..writeln('    dev: ${pkg.dev}')
        ..writeln('    kits: [${pkg.kits.map(q).join(', ')}]');
      if (pkg.error != null) b.writeln('    error: ${q(pkg.error)}');
    }

    output.createSync(recursive: true);
    fileIn(output).writeAsStringSync(b.toString());
  }
}
