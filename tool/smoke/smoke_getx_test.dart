// Teste de fumaça da fase 7 (gerência: GetX). O tool/check_kits.sh copia
// este arquivo para o test/ do example depois de colar os kits.
// ignore_for_file: avoid_relative_lib_imports
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../lib/core/font/app_font.dart';
import '../lib/core/localization/app_language.dart';
import '../lib/core/preferences/app_preferences.dart';
import '../lib/core/theme/app_theme.dart';
import 'smoke_support.dart';

void main() {
  testWidgets('troca idioma, tema e fonte na tela e salva', (tester) async {
    final prefs = AppPreferences.memory();
    final theme = ThemeStore(prefs);
    final font = FontStore(prefs);
    final language = LanguageStore(prefs);

    await tester.pumpWidget(smokeLocalization(
      language.locale,
      Builder(
        builder: (context) => Obx(() => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              theme: AppTheme.light(fontFamily: font.family),
              darkTheme: AppTheme.dark(fontFamily: font.family),
              themeMode: theme.themeMode,
              home: SmokeHome(
                onLanguage: (context, l) async {
                  await language.change(l);
                  if (context.mounted) await context.setLocale(l.locale);
                },
                onTheme: theme.change,
                onFont: font.change,
              ),
            )),
      ),
    ));

    await runSmoke(tester, prefs);
  });
}
