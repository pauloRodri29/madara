import 'dart:io';

import 'package:path/path.dart' as p;

import '../engine/i18n.dart';
import '../engine/kit_hooks.dart';
import '../engine/madara_exception.dart';
import '../engine/project_detector.dart';
import 'madara_command_runner.dart';

/// `madara i18n <add-lang|sync>`: manutenção das traduções. Lê o projeto e
/// escreve só em `madara_kit/i18n/`.
class I18nCommand extends MadaraCommand {
  I18nCommand(super.ctx) {
    addSubcommand(AddLangCommand(ctx));
    addSubcommand(SyncCommand(ctx));
  }

  @override
  String get name => 'i18n';

  @override
  String get description =>
      'Manutenção das traduções do kit i18n (lê o projeto, escreve em madara_kit/i18n/).';

  @override
  String get arguments => '<subcomando> [opções]';

  @override
  String get usage {
    final width =
        subcommands.keys.fold(0, (w, n) => n.length > w ? n.length : w);
    final subs = subcommands.values
        .map((c) => '  ${c.name.padRight(width)}   ${c.summary}')
        .join('\n');
    return '$description\n\n'
        'Uso: $invocation\n\n'
        'Subcomandos:\n$subs\n\n'
        'Exemplos:\n'
        '  madara i18n add-lang es-ES\n'
        '  madara i18n sync';
  }
}

/// Opções e leitura comuns aos subcomandos do i18n.
abstract class _I18nSubcommand extends MadaraCommand {
  _I18nSubcommand(super.ctx) {
    argParser
      ..addOption('project',
          help: 'Projeto Flutter alvo. Sem a flag, usa a pasta atual.',
          valueHelp: 'caminho')
      ..addOption('from',
          help: 'Idioma padrão (o JSON de referência). Sem a flag, lê o '
              'fallback do AppLanguage do projeto.',
          valueHelp: 'pt-BR');
  }

  @override
  String get invocation => 'madara i18n $name $arguments';

  FlutterProject detect() {
    final project = ProjectDetector()
        .detect(projectPath: argResults!['project'] as String?, cwd: ctx.cwd);
    ctx.console.out('Projeto: ${project.name} (${project.root.path})');
    return project;
  }

  Directory projectTranslations(FlutterProject project) => Directory(p.join(
      project.root.path, p.joinAll(I18nKitHook.translationsDir.split('/'))));

  Directory kitDir(FlutterProject project) =>
      Directory(p.join(project.kitOutput.path, 'i18n'));

  /// Tag do idioma padrão: `--from`, ou o fallback do `AppLanguage` do
  /// projeto, ou o da `madara_kit/i18n/`.
  String defaultTag(FlutterProject project) {
    final from = argResults!['from'] as String?;
    if (from != null) return languageFor(from).tag;
    for (final root in [project.root, kitDir(project)]) {
      final file = File(
          p.join(root.path, p.joinAll(I18nKitHook.languageFile.split('/'))));
      if (!file.existsSync()) continue;
      final tag = fallbackTag(file.readAsStringSync());
      if (tag != null) return tag;
    }
    throw const MadaraException(
      '✗ Não achei o idioma padrão: o projeto não tem '
      'lib/core/localization/app_language.dart com o fallback.\n'
      '  Indique com --from, por exemplo: --from pt-BR',
    );
  }

  Map<String, Object?> readJson(File file) => decodeJson(
      file.readAsStringSync(), p.relative(file.path, from: ctx.cwd?.path));
}

class AddLangCommand extends _I18nSubcommand {
  AddLangCommand(super.ctx);

  @override
  String get name => 'add-lang';

  @override
  String get description =>
      'Gera o JSON de um idioma novo com as chaves do idioma padrão (valores '
      '"TODO:") e imprime a linha do AppLanguage.';

  @override
  String get arguments => '<idioma> [opções]';

  @override
  Future<int> run() async {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      usageException(
          'Informe um idioma, por exemplo: madara i18n add-lang es-ES');
    }
    final lang = languageFor(rest.single);
    final project = detect();
    final base = defaultTag(project);
    if (lang.tag == base) {
      throw MadaraException('✗ ${lang.tag} já é o idioma padrão.');
    }

    final existing =
        File(p.join(projectTranslations(project).path, '${lang.tag}.json'));
    if (existing.existsSync()) {
      throw MadaraException('✗ ${lang.tag} já existe no projeto: '
          '${p.relative(existing.path, from: project.root.path)}');
    }

    final sources = [
      File(p.join(projectTranslations(project).path, '$base.json')),
      File(p.join(kitDir(project).path,
          p.joinAll(I18nKitHook.translationsDir.split('/')), '$base.json')),
    ];
    final source = sources.where((f) => f.existsSync()).firstOrNull;
    if (source == null) {
      throw MadaraException(
        '✗ Não achei $base.json em assets/translations/ do projeto nem em '
        'madara_kit/i18n/. Gere o kit (madara create i18n) ou indique --from.',
      );
    }

    final out = File(p.join(kitDir(project).path,
        p.joinAll(I18nKitHook.translationsDir.split('/')), '${lang.tag}.json'));
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(encodeJson(todoTranslations(readJson(source), lang)));

    final c = ctx.console;
    c.out('✔ Gerado: ${p.relative(out.path, from: project.root.path)} '
        '(chaves de ${p.relative(source.path, from: project.root.path)})');
    c.out('');
    c.out(
        '1. Traduza os valores "TODO:" e copie o arquivo para assets/translations/.');
    c.out('2. Cole esta linha no enum AppLanguage '
        '(lib/core/localization/app_language.dart):');
    c.out('');
    c.out('${lang.enumLine},');
    if (!lang.known) {
      c.out('');
      c.out('⚠ ${lang.tag} não está na tabela do madara: ajuste o nome e a '
          'bandeira na linha acima.');
    }
    return 0;
  }
}

class SyncCommand extends _I18nSubcommand {
  SyncCommand(super.ctx);

  @override
  String get name => 'sync';

  @override
  String get description =>
      'Gera o AppTranslations com um acessor por chave dos JSONs do projeto '
      'e confere se todos os idiomas têm as mesmas chaves.';

  @override
  Future<int> run() async {
    final project = detect();
    final dir = projectTranslations(project);
    if (!dir.existsSync()) {
      throw MadaraException(
        '✗ ${p.relative(dir.path, from: project.root.path)} não existe no '
        'projeto. Cole o kit i18n antes (madara create i18n).',
      );
    }
    final base = defaultTag(project);
    final baseFile = File(p.join(dir.path, '$base.json'));
    if (!baseFile.existsSync()) {
      throw MadaraException('✗ Falta o JSON do idioma padrão: '
          '${p.relative(baseFile.path, from: project.root.path)}');
    }
    final baseJson = readJson(baseFile);
    final baseKeys = flattenTranslations(baseJson).keys.toSet();

    final c = ctx.console;
    final others = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && f.path != baseFile.path)
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    var mismatches = 0;
    for (final f in others) {
      final keys = flattenTranslations(readJson(f)).keys.toSet();
      final missing = baseKeys.difference(keys).toList()..sort();
      final extra = keys.difference(baseKeys).toList()..sort();
      final name = p.basename(f.path);
      if (missing.isNotEmpty) {
        mismatches++;
        c.out('⚠ $name: faltam ${missing.join(', ')}');
      }
      if (extra.isNotEmpty) {
        mismatches++;
        c.out('⚠ $name: sobram ${extra.join(', ')} (não estão em $base.json)');
      }
    }

    final render = renderTranslations(baseJson, base);
    final out = File(p.join(kitDir(project).path,
        p.joinAll(I18nKitHook.translationsFile.split('/'))));
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(render.source);

    c.out('✔ Gerado: ${p.relative(out.path, from: project.root.path)} '
        '(${baseKeys.length} chaves de $base.json, '
        '${others.length + 1} idioma(s))');
    if (render.skipped.isNotEmpty) {
      c.out('  Sem acessor (não são texto nem plural): '
          '${render.skipped.join(', ')}');
    }
    c.out('  Substitua lib/core/localization/app_translations.dart por ele.');
    if (mismatches > 0) {
      c.out('  Acerte as chaves acima: o teste do kit falha com idiomas '
          'diferentes.');
    }
    return 0;
  }
}
