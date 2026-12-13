import 'dart:io';

import 'package:madara/commands/madara_command_runner.dart';
import 'package:madara/engine/i18n.dart';
import 'package:madara/engine/kit.dart';
import 'package:madara/engine/kit_generator.dart';
import 'package:madara/engine/kit_hooks.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:madara/engine/madara_exception.dart';
import 'package:madara/engine/state_management.dart';
import 'package:madara/engine/tokens.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('idiomas', () {
    test('normaliza a tag e usa a tabela interna', () {
      final l = languageFor('es_mx');
      expect(l.tag, 'es-MX');
      expect(l.identifier, 'esMX');
      expect(l.label, 'Español (México)');
      expect(l.known, isTrue);
      expect(l.enumLine, "  esMX('es', 'MX', 'Español (México)', '🇲🇽')");
    });

    test('fora da tabela: nome = código, bandeira 🌐 e textos TODO', () {
      final l = languageFor('nl-NL');
      expect(l.known, isFalse);
      expect(l.label, 'nl-NL');
      expect(l.flag, '🌐');
      expect(l.initial.first, startsWith('TODO: '));
    });

    test('tag inválida e repetida são erro', () {
      expect(() => languageFor('portugues'), throwsA(isA<MadaraException>()));
      expect(() => parseLangs(['pt-BR', 'pt_br']),
          throwsA(isA<MadaraException>()));
      expect(() => parseLangs([]), throwsA(isA<MadaraException>()));
    });
  });

  group('AppLanguage', () {
    const source = '''
enum AppLanguage {
  ptBR('pt', 'BR', 'Português (Brasil)', '🇧🇷'),
  enUS('en', 'US', 'English (US)', '🇺🇸');

  const AppLanguage(this.languageCode, this.countryCode, this.label, this.flag);

  static const AppLanguage fallback = ptBR;
}
''';

    test('troca as linhas do enum e o fallback', () {
      final out = renderAppLanguage(source, parseLangs(['es-ES', 'fr-FR']));
      expect(
          out,
          contains("  esES('es', 'ES', 'Español (España)', '🇪🇸'),\n"
              "  frFR('fr', 'FR', 'Français (France)', '🇫🇷');\n"));
      expect(out, isNot(contains('ptBR')));
      expect(out, contains('static const AppLanguage fallback = esES;'));
      expect(fallbackTag(out), 'es-ES');
    });

    test('fallbackTag lê o idioma padrão', () {
      expect(fallbackTag(source), 'pt-BR');
      expect(fallbackTag('class X {}'), isNull);
    });
  });

  group('JSON', () {
    final json = <String, Object?>{
      'common': {'confirm': 'Confirmar'},
      'greeting': 'Olá, {name}',
      'items': {'one': '{count} item', 'other': '{count} itens'},
      'tags': ['a', 'b'],
    };

    test('flatten trata plural como uma chave só', () {
      expect(flattenTranslations(json).keys,
          ['common.confirm', 'greeting', 'items', 'tags']);
      expect(isPlural(json['items']), isTrue);
      expect(isPlural(json['common']), isFalse);
    });

    test('todoTranslations mantém as chaves e marca TODO', () {
      final todo = todoTranslations(json, languageFor('es-ES'));
      expect(todo['greeting'], 'TODO: Olá, {name}');
      expect((todo['items'] as Map)['one'], 'TODO: {count} item');
      // chave inicial conhecida já vem traduzida
      expect((todo['common'] as Map)['confirm'], 'Confirmar');
      expect(flattenTranslations(todo).keys, flattenTranslations(json).keys);
    });
  });

  group('AppTranslations', () {
    test('getter, argumentos nomeados e plural', () {
      final r = renderTranslations({
        'common': {'confirm': 'Confirmar'},
        'greeting': 'Olá, {name}',
        'items': {'one': '{count} item em {place}', 'other': '{count} itens'},
        'tags': ['a'],
      }, 'pt-BR');
      expect(
          r.source,
          contains('static String get commonConfirm => '
              "'common.confirm'.tr();"));
      expect(
          r.source, contains('static String greeting({required String name})'));
      expect(r.source, contains("'greeting'.tr(namedArgs: {'name': name})"));
      expect(r.source,
          contains('static String items(int count, {required String place})'));
      expect(r.source, contains("'items'.plural(count, name: 'count'"));
      expect(r.skipped, ['tags']);
      expect(r.source, contains("    'tags',\n")); // continua em keys
    });

    test('nome reservado ganha sufixo; nomes repetidos são erro', () {
      expect(accessorName('continue'), 'continueText');
      expect(accessorName('login.badge_label'), 'loginBadgeLabel');
      expect(accessorName('2fa.title'), 'k2faTitle');
      expect(
        () => renderTranslations({
          'a_b': 'x',
          'a': {'b': 'y'}
        }, 'pt-BR'),
        throwsA(isA<MadaraException>()),
      );
    });
  });

  group('kit i18n real', () {
    final kit = KitRepository.load(madaraRoot).kits['i18n']!;

    String read(String rel) =>
        File(p.join(kit.filesDir.path, rel)).readAsStringSync();

    test('os arquivos do kit são a saída do gerador com os idiomas padrão', () {
      final langs = parseLangs(defaultLangs);
      final language = read(I18nKitHook.languageFile);
      expect(renderAppLanguage(language, langs), language);
      expect(read(I18nKitHook.translationsFile),
          renderTranslations(langs.first.initialJson, langs.first.tag).source);
      for (final l in langs) {
        expect(read('${I18nKitHook.translationsDir}/${l.tag}.json'),
            encodeJson(l.initialJson));
      }
    });
  });

  test('filterStateBlocks mantém só a gerência escolhida', () {
    const doc = 'a\n<!-- state:mobx -->\nM\n<!-- /state -->\n'
        '<!-- state:getx,none -->\nG\n<!-- /state -->\nb\n';
    expect(filterStateBlocks(doc, StateManagement.mobx), 'a\nM\nb\n');
    expect(filterStateBlocks(doc, StateManagement.none), 'a\nG\nb\n');
    expect(filterStateBlocks(doc, null), 'a\nM\nG\nb\n');
  });

  test('token de texto recusa aspas, barra e cifrão', () {
    const font = TokenSpec(
        flag: 'font',
        file: 'f.dart',
        placeholder: 'Roboto',
        format: TokenFormat.string);
    expect(formatTokenValue(font, ' Inter '), 'Inter');
    expect(formatTokenValue(font, 'Plus Jakarta Sans'), 'Plus Jakarta Sans');
    for (final bad in ["In'ter", r'In$ter', r'In\ter', '']) {
      expect(() => formatTokenValue(font, bad), throwsA(isA<MadaraException>()),
          reason: bad);
    }
  });

  group('CLI', () {
    late FakeConsole console;

    Future<int> madara(List<String> args, {required Directory cwd}) =>
        MadaraCommandRunner(MadaraContext(
          console: console,
          processRunner: FakeRunner(),
          cwd: cwd,
          loadRepo: () async => KitRepository.load(madaraRoot),
        )).execute(args);

    setUp(() => console = FakeConsole());

    String kitFile(Directory app, String rel) =>
        File(p.join(app.path, 'madara_kit', rel)).readAsStringSync();

    test('create i18n --langs gera um JSON por idioma e a variante', () async {
      final app = flutterProject(tempDir());
      final code = await madara([
        'create', 'i18n', '--langs', 'es-ES,nl-NL', //
        '--state', 'getx', '--yes', '--no-install',
      ], cwd: app);
      expect(code, 0, reason: console.errors.toString());

      final dir =
          Directory(p.join(app.path, 'madara_kit/i18n/assets/translations'));
      expect(dir.listSync().map((f) => p.basename(f.path)).toList()..sort(),
          ['es-ES.json', 'nl-NL.json']);
      final language =
          kitFile(app, 'i18n/lib/core/localization/app_language.dart');
      expect(language, contains('static const AppLanguage fallback = esES;'));
      expect(language, contains("nlNL('nl', 'NL', 'nl-NL', '🌐')"));
      expect(kitFile(app, 'i18n/lib/core/localization/language_store.dart'),
          contains('GetxController'));

      final readme = kitFile(app, 'i18n/README.md');
      expect(readme, contains('nl-NL não está na tabela'));
      expect(readme, contains('assets/translations/nl-NL.json'));
      expect(readme, contains('`get: '));
      expect(readme, isNot(contains('<!-- state')));
      expect(console.output.toString(), contains('⚠ nl-NL'));
    });

    test('--langs inválida: código 1 sem criar nada', () async {
      final app = flutterProject(tempDir());
      final code = await madara(
          ['create', 'i18n', '--langs', 'xx', '--state', 'none', '--yes'],
          cwd: app);
      expect(code, 1);
      expect(console.errors.toString(), contains('idioma-PAÍS'));
      expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
    });

    test('valor de token inválido: erro antes de escrever qualquer kit',
        () async {
      final app = flutterProject(tempDir());
      final code = await madara([
        'create', 'preferences', 'font', '--font', "In'ter", //
        '--state', 'none', '--yes', '--no-install',
      ], cwd: app);
      expect(code, 1);
      expect(console.errors.toString(), contains('--font'));
      expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
    });

    test('i18n sem subcomando: código 64 com a ajuda em português', () async {
      final app = flutterProject(tempDir());
      expect(await madara(['i18n'], cwd: app), 64);
      expect(console.errors.toString(), contains('Falta o subcomando'));
      expect(console.errors.toString(), contains('add-lang'));
    });

    test('kits com variantes copiam a gerência pedida', () async {
      final app = flutterProject(tempDir());
      final code = await madara([
        'create', 'theme', 'font', '--state', 'mobx', //
        '--font', 'Inter', '--yes', '--no-install',
      ], cwd: app);
      expect(code, 0, reason: console.errors.toString());
      expect(kitFile(app, 'theme/lib/core/theme/theme_store.dart'),
          contains("part 'theme_store.g.dart';"));
      expect(kitFile(app, 'font/lib/core/font/app_font.dart'),
          contains("const String appFontFamily = 'Inter';"));
      expect(kitFile(app, 'README.md'), contains('build_runner build'));
      expect(
          File(p.join(app.path, 'madara_kit/PACOTE_mobx_codegen.md'))
              .existsSync(),
          isTrue);
    });

    test('i18n add-lang usa o JSON padrão da madara_kit/', () async {
      final app = flutterProject(tempDir());
      await madara(
          ['create', 'i18n', '--state', 'none', '--yes', '--no-install'],
          cwd: app);
      console = FakeConsole();

      expect(await madara(['i18n', 'add-lang', 'fr-FR'], cwd: app), 0,
          reason: console.errors.toString());
      final json = kitFile(app, 'i18n/assets/translations/fr-FR.json');
      expect(json, contains('"confirm": "Confirmer"'));
      expect(console.output.toString(),
          contains("frFR('fr', 'FR', 'Français (France)', '🇫🇷'),"));
    });

    test('i18n add-lang recusa idioma que o projeto já tem', () async {
      final app = flutterProject(tempDir());
      writeFile(app, 'lib/core/localization/app_language.dart', '''
enum AppLanguage {
  ptBR('pt', 'BR', 'Português (Brasil)', '🇧🇷');
  static const AppLanguage fallback = ptBR;
}''');
      writeFile(app, 'assets/translations/pt-BR.json', '{"a": "A"}');
      writeFile(app, 'assets/translations/en-US.json', '{"a": "A"}');
      expect(await madara(['i18n', 'add-lang', 'en-US'], cwd: app), 1);
      expect(console.errors.toString(), contains('já existe no projeto'));
    });

    test('i18n sync gera o AppTranslations e aponta chaves diferentes',
        () async {
      final app = flutterProject(tempDir());
      writeFile(app, 'assets/translations/pt-BR.json',
          '{"home": {"title": "Início", "hello": "Olá, {name}"}}');
      writeFile(app, 'assets/translations/en-US.json',
          '{"home": {"title": "Home"}, "extra": "x"}');

      expect(await madara(['i18n', 'sync', '--from', 'pt-BR'], cwd: app), 0,
          reason: console.errors.toString());
      final out =
          kitFile(app, 'i18n/lib/core/localization/app_translations.dart');
      expect(out, contains('static String get homeTitle'));
      expect(out, contains('static String homeHello({required String name})'));
      final log = console.output.toString();
      expect(log, contains('en-US.json: faltam home.hello'));
      expect(log, contains('en-US.json: sobram extra'));
      // nada escrito fora da madara_kit/
      expect(
          File(p.join(app.path, 'lib/core/localization/app_translations.dart'))
              .existsSync(),
          isFalse);
    });

    test('i18n sync sem idioma padrão conhecido pede --from', () async {
      final app = flutterProject(tempDir());
      writeFile(app, 'assets/translations/pt-BR.json', '{}');
      expect(await madara(['i18n', 'sync'], cwd: app), 1);
      expect(console.errors.toString(), contains('--from'));
    });
  });

  test('generator desconhecido no kit.yaml é erro', () {
    final base = tempDir();
    writeFile(base, 'k/kit.yaml', 'name: k\ngenerator: nada\n');
    expect(() => Kit.load(Directory(p.join(base.path, 'k'))),
        throwsA(isA<MadaraException>()));
  });

  test('CreateOptions sem langs usa os idiomas padrão', () {
    expect(() => const I18nKitHook().check(const CreateOptions()),
        returnsNormally);
  });
}
