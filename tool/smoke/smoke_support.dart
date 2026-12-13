// Apoio dos testes de fumaça da fase 7 (copiado com eles para o test/).
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/core/font/app_font.dart';
import '../lib/core/localization/app_language.dart';
import '../lib/core/preferences/app_preferences.dart';
import '../lib/core/theme/app_theme.dart';

/// Lê os JSONs do disco (sem depender do `assets:` do pubspec no teste).
class _FileLoader extends AssetLoader {
  const _FileLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) => Future.value(
      jsonDecode(File('$path/${locale.languageCode}-${locale.countryCode}.json')
          .readAsStringSync()) as Map<String, dynamic>);
}

Widget smokeLocalization(Locale start, Widget child) => EasyLocalization(
      supportedLocales: AppLanguage.locales,
      path: AppLanguage.translationsPath,
      fallbackLocale: AppLanguage.fallback.locale,
      startLocale: start,
      saveLocale: false,
      assetLoader: const _FileLoader(),
      child: child,
    );

/// Tela com um botão para cada troca.
class SmokeHome extends StatelessWidget {
  const SmokeHome({
    super.key,
    required this.onLanguage,
    required this.onTheme,
    required this.onFont,
  });

  final Future<void> Function(BuildContext, AppLanguage) onLanguage;
  final Future<void> Function(AppThemeMode) onTheme;
  final Future<void> Function(AppFont) onFont;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Text(AppTranslations.commonConfirm, key: const Key('label')),
          TextButton(
            key: const Key('language'),
            onPressed: () => onLanguage(context, AppLanguage.values.last),
            child: const Text('idioma'),
          ),
          TextButton(
            key: const Key('theme'),
            onPressed: () => onTheme(AppThemeMode.dark),
            child: const Text('tema'),
          ),
          TextButton(
            key: const Key('font'),
            onPressed: () => onFont(AppFont.system),
            child: const Text('fonte'),
          ),
        ]),
      );
}

String _label(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('label'))).data!;

ThemeData _theme(WidgetTester tester) =>
    Theme.of(tester.element(find.byKey(const Key('label'))));

/// Confere o estado inicial, aperta os três botões e confere a tela e as
/// preferências.
Future<void> runSmoke(WidgetTester tester, AppPreferences prefs) async {
  await tester.pumpAndSettle();
  final first = AppLanguage.fallback;
  final last = AppLanguage.values.last;
  final firstLabel = _label(tester);
  expect(firstLabel, isNot('common.confirm'), reason: 'tradução carregada');
  expect(_theme(tester).textTheme.bodyMedium?.fontFamily, appFontFamily);

  await tester.tap(find.byKey(const Key('language')));
  await tester.pumpAndSettle();
  if (last != first) expect(_label(tester), isNot(firstLabel));
  expect(prefs.get(AppPrefKeys.language), last.tag);

  await tester.tap(find.byKey(const Key('theme')));
  await tester.pumpAndSettle();
  expect(_theme(tester).brightness, Brightness.dark);
  expect(prefs.get(AppPrefKeys.themeMode), 'dark');

  await tester.tap(find.byKey(const Key('font')));
  await tester.pumpAndSettle();
  // AppFont.system = fonte padrão da plataforma (a de um ThemeData sem família).
  expect(_theme(tester).textTheme.bodyMedium?.fontFamily,
      ThemeData().textTheme.bodyMedium?.fontFamily);
  expect(prefs.get(AppPrefKeys.font), 'system');
}
