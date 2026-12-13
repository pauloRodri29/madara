import 'dart:io';

import 'package:path/path.dart' as p;

import 'console.dart';
import 'feature.dart';
import 'kit.dart';
import 'kit_hooks.dart';
import 'kit_repository.dart';
import 'kit_resolver.dart';
import 'madara_exception.dart';
import 'madara_state.dart';
import 'package_installer.dart';
import 'process_runner.dart';
import 'project_detector.dart';
import 'state_management.dart';
import 'tokens.dart';

/// Opções do `madara create`.
class CreateOptions {
  const CreateOptions({
    this.kits = const [],
    this.state,
    this.projectPath,
    this.langs,
    this.tokens = const {},
    this.install = true,
    this.force = false,
    this.yes = false,
    this.feature,
  });

  final List<String> kits;
  final StateManagement? state;
  final String? projectPath;
  final List<String>? langs;

  /// Valores das flags de token (`primary`, `font`, `radius`…).
  final Map<String, String> tokens;
  final bool install;
  final bool force;
  final bool yes;

  /// `madara create feature <nome>`: gera só a feature, a partir do modelo
  /// do kit arch.
  final String? feature;
}

/// Gera a `madara_kit/` de um projeto. Nunca escreve na `lib/` do projeto:
/// as únicas escritas fora da `madara_kit/` são o `.gitignore` (com
/// confirmação) e os pacotes (`flutter pub add`).
class KitGenerator {
  KitGenerator({
    required this.repo,
    required this.console,
    ProcessRunner? runner,
    PackageInstaller? installer,
    this.cwd,
    DateTime Function()? clock,
  })  : installer =
            installer ?? PackageInstaller(runner ?? SystemProcessRunner()),
        _clock = clock ?? DateTime.now;

  final KitRepository repo;
  final Console console;
  final PackageInstaller installer;
  final Directory? cwd;
  final DateTime Function() _clock;

  Future<void> create(CreateOptions o) async {
    final project =
        ProjectDetector().detect(projectPath: o.projectPath, cwd: cwd);
    console.out('Projeto: ${project.name} (${project.root.path})');

    final prompter = Prompter(console, yes: o.yes);

    // ── 1. Decisões (todas antes de escrever qualquer arquivo) ─────────────
    final output = project.kitOutput;
    final madara = MadaraState.load(output);
    final kits = o.feature != null
        ? [_featureKit(o)]
        : KitResolver(repo)
            .resolve(o.kits.isNotEmpty ? o.kits : _askKits(prompter));

    final needsState = kits.any((k) => k.needsState);
    StateManagement? state = o.state;
    if (needsState && state == null) {
      final suggestion = StateManagement.tryParse(madara.state) ??
          StateManagement.suggest(project.dependencies);
      final options = {for (final s in StateManagement.values) s.name: s.label};
      state = StateManagement.tryParse(prompter.choose(
        'Gerência de estado (sugerida: ${suggestion.name})',
        options,
        defaultKey: suggestion.name,
        flagHint: '--state mobx|getx|none (ou --yes para aceitar a sugestão)',
      ));
    }

    _warnUnusedFlags(o, kits);

    final toWrite = <Kit>[];
    final skipped = <Kit>[];
    for (final kit in kits) {
      final dir = Directory(p.join(output.path, kit.name));
      if (!dir.existsSync() || o.force) {
        toWrite.add(kit);
        continue;
      }
      final answer = prompter.choose(
        'madara_kit/${kit.name}/ já existe',
        {'s': 'substituir', 'p': 'pular'},
        defaultKey: 'p',
        flagHint: '--force (substituir) ou --yes (pular)',
      );
      (answer == 's' ? toWrite : skipped).add(kit);
    }
    for (final kit in toWrite) {
      if (kit.generator != null) kitHooks[kit.generator]!.check(o);
      // Valores das flags de token: erro aqui, antes de escrever qualquer kit.
      for (final spec in kit.tokens.values) {
        final raw = o.tokens[spec.flag];
        if (raw != null) formatTokenValue(spec, raw);
      }
    }

    final gitignore = File(p.join(project.root.path, '.gitignore'));
    var addGitignore = false;
    if (!_gitignoreHasKit(gitignore) && !madara.gitignoreDeclined) {
      addGitignore = prompter.choose(
            'Adicionar madara_kit/ ao .gitignore do projeto?',
            {'s': 'sim', 'n': 'não'},
            defaultKey: 's',
            flagHint: '--yes (adiciona)',
          ) ==
          's';
      if (!addGitignore) madara.gitignoreDeclined = true;
    }

    // ── 2. Escrita ─────────────────────────────────────────────────────────
    final now = _clock().toIso8601String().split('.').first;
    final notes = <String>[];
    for (final kit in toWrite) {
      notes.addAll(_writeKit(kit, output, state, o, now));
      madara.kits[kit.name] = GeneratedKit(
        name: kit.name,
        madaraVersion: repo.version,
        generatedAt: now,
      );
    }
    madara.madaraVersion = repo.version;
    if (state != null) madara.state = state.name;

    if (addGitignore) _appendGitignore(gitignore);

    // ── 3. Pacotes ─────────────────────────────────────────────────────────
    final wanted = <String, PendingPackage>{};
    for (final kit in kits) {
      final set = kit.packagesFor(state);
      for (final (map, dev) in [
        (set.packages, false),
        (set.devPackages, true)
      ]) {
        for (final e in map.entries) {
          final prev = wanted[e.key];
          wanted[e.key] = PendingPackage(
            name: e.key,
            version: e.value,
            dev: dev,
            kits: [...?prev?.kits, kit.name],
          );
        }
      }
    }
    final report = await installer.install(
      project,
      wanted.values,
      runInstall: o.install,
    );
    for (final name in [...report.installed, ...report.alreadyInProject]) {
      madara.pending.remove(name);
    }
    for (final pkg in report.pending) {
      madara.pending[pkg.name] = pkg;
    }

    madara.save(output);
    _writeAnalysisOptions(output);
    writeGeneralReadme(project, madara);

    // ── 4. Resumo ──────────────────────────────────────────────────────────
    console.out();
    console.out('✔ Gerados: ${_names(toWrite)}');
    for (final note in notes) {
      console.out('  ⚠ $note');
    }
    if (skipped.isNotEmpty) {
      console.out('  Pulados (já existiam): ${_names(skipped)}');
    }
    if (needsState) console.out('  Gerência de estado: ${state!.label}');
    if (report.installed.isNotEmpty) {
      console.out('  Pacotes instalados: ${report.installed.join(', ')}');
    }
    if (report.pending.isNotEmpty) {
      console.out(
          '  Pacotes pendentes: ${report.pending.map((p) => p.name).join(', ')} '
          '(veja madara_kit/PACOTE_<nome>.md; tente de novo com madara deps)');
    }
    if (addGitignore) console.out('  madara_kit/ adicionada ao .gitignore');
    console.out('  Leia: ${p.join(output.path, 'README.md')}');
  }

  /// O "kit" de `madara create feature <nome>`: o modelo em
  /// `kits/arch/feature/`, com os pacotes do arch e o gerador `feature`. Não
  /// puxa o arch (ele já foi colado antes).
  Kit _featureKit(CreateOptions o) {
    final arch = repo.kits['arch'];
    if (arch == null || !arch.isReleased) {
      throw const MadaraException(
        '✗ madara create feature precisa do kit arch, que não está liberado '
        'nesta versão.',
      );
    }
    final name = featureNameFrom(o.feature!);
    return Kit(
      name: 'feature_${name.snake}',
      description: 'Feature ${name.snake} (madara create feature)',
      status: KitStatus.released,
      phase: arch.phase,
      requires: const [],
      packageSet: arch.packageSet,
      packagesByState: arch.packagesByState,
      stateVariants: true,
      tokens: const {},
      dir: Directory(p.join(arch.dir.path, 'feature')),
      generator: 'feature',
    );
  }

  /// O `doc.md` do kit, ajustado pelo gerador dele (se houver).
  String _doc(Kit kit, CreateOptions o) {
    final doc = kit.docFile.readAsStringSync();
    return kit.generator == null ? doc : kitHooks[kit.generator]!.doc(doc, o);
  }

  /// Descrição de um kit gerado (features não estão no repositório).
  String _description(String name) =>
      repo.kits[name]?.description ??
      (name.startsWith('feature_')
          ? 'Feature criada por madara create feature'
          : '');

  List<String> _askKits(Prompter prompter) {
    final released = repo.released.map((k) => k.name).toList();
    if (released.isEmpty) {
      throw const MadaraException('✗ Nenhum kit liberado nesta versão.');
    }
    final answer = prompter.ask(
      'Quais kits? (separados por espaço; liberados: ${released.join(', ')})',
      defaultValue: released.join(' '),
      flagHint: 'madara create <kits…> (ou --yes para os liberados)',
    );
    return answer.split(RegExp(r'[\s,]+')).where((s) => s.isNotEmpty).toList();
  }

  void _warnUnusedFlags(CreateOptions o, List<Kit> kits) {
    final accepted = {for (final k in kits) ...k.tokens.keys};
    for (final flag in o.tokens.keys) {
      if (!accepted.contains(flag)) {
        console.out('⚠ --$flag ignorada: nenhum kit gerado usa esse token.');
      }
    }
    if (o.langs != null && !kits.any((k) => k.name == 'i18n')) {
      console.out('⚠ --langs ignorada: o kit i18n não foi pedido.');
    }
  }

  /// Grava `madara_kit/<kit>/`; devolve os avisos do gerador do kit.
  List<String> _writeKit(
    Kit kit,
    Directory output,
    StateManagement? state,
    CreateOptions o,
    String now,
  ) {
    final dest = Directory(p.join(output.path, kit.name));
    if (dest.existsSync()) dest.deleteSync(recursive: true);
    dest.createSync(recursive: true);

    if (kit.filesDir.existsSync()) _copyTree(kit.filesDir, dest);
    if (kit.stateVariants &&
        state != null &&
        kit.variantDir(state).existsSync()) {
      _copyTree(kit.variantDir(state), dest);
    }

    final notes = kit.generator == null
        ? const <String>[]
        : kitHooks[kit.generator]!.apply(dest, o);

    for (final spec in kit.tokens.values) {
      final raw = o.tokens[spec.flag];
      if (raw == null) continue;
      final file = File(p.join(dest.path, spec.file));
      file.writeAsStringSync(applyToken(
        file.readAsStringSync(),
        spec,
        formatTokenValue(spec, raw),
        kit.name,
      ));
    }

    final files = [
      for (final f in dest.listSync(recursive: true).whereType<File>())
        p.posix.joinAll(p.split(p.relative(f.path, from: dest.path))),
    ]..sort();
    File(p.join(dest.path, 'README.md'))
        .writeAsStringSync(_kitReadme(kit, o, files, state, now, notes));
    return notes;
  }

  /// Copia [from] para [to].
  void _copyTree(Directory from, Directory to) {
    for (final entity in from.listSync(recursive: true)) {
      if (entity is! File) continue;
      final rel = p.relative(entity.path, from: from.path);
      final target = File(p.join(to.path, rel));
      target.parent.createSync(recursive: true);
      entity.copySync(target.path);
    }
  }

  String _kitReadme(
    Kit kit,
    CreateOptions o,
    List<String> files,
    StateManagement? state,
    String now,
    List<String> notes,
  ) {
    final doc = kit.docFile.existsSync()
        ? filterStateBlocks(_doc(kit, o), state).trimRight()
        : '# Kit ${kit.name}\n\n${kit.description}';
    final pkgs = kit.packagesFor(state);
    final b = StringBuffer(doc)
      ..writeln()
      ..writeln();
    if (notes.isNotEmpty) {
      b
        ..writeln('## Avisos da geração')
        ..writeln();
      for (final n in notes) {
        b.writeln('- $n');
      }
      b.writeln();
    }
    b
      ..writeln('## 6. Arquivos criados, pacotes e versão do madara')
      ..writeln()
      ..writeln('Arquivos:')
      ..writeln();
    for (final f in files) {
      b.writeln('- `$f`');
    }
    b
      ..writeln()
      ..writeln('Pacotes: ${pkgs.isEmpty ? 'nenhum.' : ''}');
    for (final e in pkgs.packages.entries) {
      b.writeln('- `${e.key}: ${e.value}`');
    }
    for (final e in pkgs.devPackages.entries) {
      b.writeln('- `${e.key}: ${e.value}` (dev)');
    }
    if (kit.requires.isNotEmpty) {
      b
        ..writeln()
        ..writeln(
            'Requer, colados antes: ${kit.requires.map((r) => '`$r`').join(', ')}.');
    }
    b
      ..writeln()
      ..writeln('Gerado pelo madara ${repo.version} em $now'
          '${kit.needsState && state != null ? ', gerência de estado: ${state.label}' : ''}.');
    return b.toString();
  }

  /// README geral, refeito a cada comando a partir do `madara.yaml` e do que
  /// está em disco.
  void writeGeneralReadme(FlutterProject project, MadaraState madara) {
    final output = project.kitOutput;
    final order = _pasteOrder(madara.kits.keys);

    final b = StringBuffer()
      ..writeln('# madara_kit')
      ..writeln()
      ..writeln('Gerado pelo madara ${repo.version} para **${project.name}**. '
          'Esta pasta é só de saída: copie cada kit para o projeto e depois apague-a. '
          'O `analysis_options.yaml` daqui tira a pasta do `flutter analyze` do projeto '
          '(os testes de um kit só compilam depois de colar os kits que ele requer).')
      ..writeln()
      ..writeln('## Kits gerados')
      ..writeln()
      ..writeln('| Kit | O que é | madara | Gerado em |')
      ..writeln('|---|---|---|---|');
    for (final name in order) {
      final g = madara.kits[name]!;
      b.writeln('| [$name]($name/README.md) | ${_description(name)} '
          '| ${g.madaraVersion} | ${g.generatedAt} |');
    }

    b
      ..writeln()
      ..writeln('## Ordem de colagem')
      ..writeln()
      ..writeln(
          'Cole nesta ordem (cada kit depois dos que ele requer). Para cada '
          'kit, copie as pastas `lib/`, `test/` e `assets/` de `madara_kit/<kit>/` '
          'para a raiz do projeto.')
      ..writeln();
    for (var i = 0; i < order.length; i++) {
      b.writeln('${i + 1}. `${order[i]}`');
    }

    b
      ..writeln()
      ..writeln('## Gerência de estado')
      ..writeln()
      ..writeln(madara.state == null
          ? 'Nenhum kit gerado depende de gerência de estado.'
          : StateManagement.tryParse(madara.state)?.label ?? madara.state!);
    if (madara.state == StateManagement.mobx.name) {
      b
        ..writeln()
        ..writeln('Com MobX, depois de colar, gere os arquivos `.g.dart`:')
        ..writeln()
        ..writeln('```')
        ..writeln('dart run build_runner build -d')
        ..writeln('```');
    }

    b
      ..writeln()
      ..writeln('## Pacotes pendentes')
      ..writeln();
    if (madara.pending.isEmpty) {
      b.writeln('Nenhum.');
    } else {
      for (final pkg in madara.pending.values) {
        b.writeln('- `${pkg.spec}`${pkg.dev ? ' (dev)' : ''}, para '
            '${pkg.kits.join(', ')}: [PACOTE_${pkg.name}.md](PACOTE_${pkg.name}.md)');
      }
      b
        ..writeln()
        ..writeln('Depois de resolver, rode `madara deps`.');
    }

    final conflicts = alreadyInProject(project, order);
    b
      ..writeln()
      ..writeln('## Já no projeto: conferir antes de colar')
      ..writeln()
      ..writeln(conflicts.isEmpty
          ? 'Nenhum arquivo dos kits existe no projeto.'
          : 'Estes arquivos já existem no projeto com o mesmo caminho. '
              'Compare antes de substituir:');
    if (conflicts.isNotEmpty) b.writeln();
    for (final e in conflicts.entries) {
      for (final f in e.value) {
        b.writeln('- `${e.key}`: `$f`');
      }
    }

    output.createSync(recursive: true);
    File(p.join(output.path, 'README.md')).writeAsStringSync(b.toString());
  }

  /// Arquivos de cada kit da `madara_kit/` que já existem no projeto.
  Map<String, List<String>> alreadyInProject(
    FlutterProject project,
    Iterable<String> kitNames,
  ) {
    final result = <String, List<String>>{};
    for (final name in kitNames) {
      final dir = Directory(p.join(project.kitOutput.path, name));
      if (!dir.existsSync()) continue;
      final hits = <String>[];
      for (final f in dir.listSync(recursive: true).whereType<File>()) {
        final rel = p.relative(f.path, from: dir.path);
        if (rel == 'README.md') continue;
        if (File(p.join(project.root.path, rel)).existsSync()) {
          hits.add(p.posix.joinAll(p.split(rel)));
        }
      }
      if (hits.isNotEmpty) result[name] = hits..sort();
    }
    return result;
  }

  /// Ordem topológica dos kits já gerados (os que não existem mais no
  /// repositório vão no fim).
  List<String> _pasteOrder(Iterable<String> names) {
    final known = names.where(repo.kits.containsKey).toList();
    final ordered = <String>[];
    final seen = <String>{};
    void visit(String n) {
      if (!seen.add(n)) return;
      for (final dep in repo.kits[n]?.requires ?? const <String>[]) {
        if (known.contains(dep)) visit(dep);
      }
      ordered.add(n);
    }

    known.forEach(visit);
    return [...ordered, ...names.where((n) => !repo.kits.containsKey(n))];
  }

  /// A `madara_kit/` fica dentro do projeto, mas os kits só compilam depois
  /// de colados: este arquivo tira a pasta do `flutter analyze`.
  static void _writeAnalysisOptions(Directory output) {
    File(p.join(output.path, 'analysis_options.yaml')).writeAsStringSync(
      '# Gerado pelo madara: a madara_kit/ fica fora do flutter analyze do\n'
      '# projeto (os kits só compilam depois de colados).\n'
      'analyzer:\n'
      '  exclude:\n'
      '    - "**"\n',
    );
  }

  static bool _gitignoreHasKit(File gitignore) {
    if (!gitignore.existsSync()) return false;
    return gitignore.readAsLinesSync().map((l) => l.trim()).any((l) =>
        l == 'madara_kit' ||
        l == 'madara_kit/' ||
        l == '/madara_kit' ||
        l == '/madara_kit/');
  }

  static void _appendGitignore(File gitignore) {
    final existing = gitignore.existsSync() ? gitignore.readAsStringSync() : '';
    final sep = existing.isEmpty || existing.endsWith('\n') ? '' : '\n';
    gitignore.writeAsStringSync(
      '$existing$sep\n# Saída do madara (copie e cole; não versionar)\nmadara_kit/\n',
    );
  }

  static String _names(List<Kit> kits) =>
      kits.isEmpty ? 'nenhum' : kits.map((k) => k.name).join(', ');
}

final _stateBlock = RegExp(
  r'<!-- state:([a-z,]+) -->\r?\n?([\s\S]*?)<!-- /state -->\r?\n?',
);

/// Mantém no `doc.md` só os blocos `<!-- state:mobx,getx --> … <!-- /state -->`
/// da gerência [state] (sem gerência, mantém todos).
String filterStateBlocks(String doc, StateManagement? state) =>
    doc.replaceAllMapped(_stateBlock, (m) {
      if (state == null || m[1]!.split(',').contains(state.name)) return m[2]!;
      return '';
    });
