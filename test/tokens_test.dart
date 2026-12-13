import 'dart:io';

import 'package:madara/engine/kit.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:madara/engine/madara_exception.dart';
import 'package:madara/engine/state_management.dart';
import 'package:madara/engine/tokens.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  const color = TokenSpec(
      flag: 'primary',
      file: 'lib/c.dart',
      placeholder: '0xFF0B6BCB',
      format: TokenFormat.color);

  test('cor "#RRGGBB" vira 0xFFRRGGBB', () {
    expect(formatTokenValue(color, '#02a2ff'), '0xFF02A2FF');
    expect(
        () => formatTokenValue(color, 'azul'), throwsA(isA<MadaraException>()));
  });

  test('número inteiro sai sem casas decimais', () {
    const radius = TokenSpec(
        flag: 'radius',
        file: 'x',
        placeholder: '15',
        format: TokenFormat.number);
    expect(formatTokenValue(radius, '12'), '12');
    expect(formatTokenValue(radius, '12.5'), '12.5');
    expect(
        () => formatTokenValue(radius, '-1'), throwsA(isA<MadaraException>()));
  });

  test('aplica quando o placeholder aparece uma vez', () {
    expect(applyToken('a = 0xFF0B6BCB;', color, '0xFF111111', 'colors'),
        'a = 0xFF111111;');
  });

  test('placeholder ausente ou repetido é erro', () {
    expect(() => applyToken('nada', color, 'x', 'colors'),
        throwsA(isA<MadaraException>()));
    expect(() => applyToken('0xFF0B6BCB 0xFF0B6BCB', color, 'x', 'colors'),
        throwsA(isA<MadaraException>()));
  });

  test('validateKitTokens aponta placeholder repetido e arquivo ausente', () {
    final repo = fakeRepo(tempDir(), {
      'colors': '''
status: released
tokens:
  primary: { file: lib/c.dart, placeholder: "0xFF0B6BCB", format: color }
  info: { file: lib/nao_existe.dart, placeholder: "1" }
''',
    }, files: {
      'colors': {'lib/c.dart': 'a = 0xFF0B6BCB; b = 0xFF0B6BCB;'},
    });
    final problems = validateKitTokens(repo.kits['colors']!);
    expect(problems, hasLength(2));
    expect(problems.first, contains('2 vez(es)'));
    expect(problems.last, contains('não existe'));
  });

  group('kits reais do repositório', () {
    final repo = KitRepository.load(madaraRoot);

    test('todo token de todo kit tem o placeholder exatamente uma vez', () {
      final problems = [
        for (final k in repo.kits.values) ...validateKitTokens(k)
      ];
      expect(problems, isEmpty);
    });

    test('todo kit liberado tem doc.md e arquivos', () {
      for (final k in repo.released) {
        expect(k.docFile.existsSync(), isTrue, reason: '${k.name}/doc.md');
        expect(k.filesDir.existsSync(), isTrue, reason: '${k.name}/files');
      }
    });

    test('requires e atalhos só citam kits existentes', () {
      for (final k in repo.kits.values) {
        for (final r in k.requires) {
          expect(repo.kits, contains(r), reason: '${k.name} requer $r');
        }
      }
      for (final names in repo.aliases.values) {
        for (final n in names) {
          expect(repo.kits, contains(n));
        }
      }
    });

    test('nenhum arquivo de kit carrega dados do AmorimPCP', () {
      final forbidden =
          RegExp(r'apiKey|https://|allinsys|amorimpcp', caseSensitive: false);
      for (final k in repo.kits.values) {
        for (final f in kitSourceFiles(k)) {
          expect(forbidden.hasMatch(f.readAsStringSync()), isFalse,
              reason: f.path);
        }
      }
    });

    test('import package: só de flutter e dos pacotes do kit', () {
      final pkgImport = RegExp(r"import 'package:(\w+)/");
      for (final k in repo.kits.values) {
        final allowed = {
          'flutter',
          'flutter_test',
          ...k.packageSet.packages.keys,
          for (final s in k.packagesByState.values) ...s.packages.keys,
        };
        for (final f in kitSourceFiles(k)) {
          for (final m in pkgImport.allMatches(f.readAsStringSync())) {
            expect(allowed, contains(m[1]), reason: f.path);
          }
        }
      }
    });

    test('kit com variantes tem as três gerências', () {
      for (final k in repo.released.where((k) => k.stateVariants)) {
        for (final s in StateManagement.values) {
          expect(k.variantDir(s).existsSync(), isTrue,
              reason: '${k.name}/variants/${s.name}');
        }
      }
    });
  });
}

/// Arquivos de `files/` e de todas as variantes de [k].
Iterable<File> kitSourceFiles(Kit k) sync* {
  for (final dir in [
    k.filesDir,
    for (final s in StateManagement.values) k.variantDir(s),
  ]) {
    if (!dir.existsSync()) continue;
    yield* dir.listSync(recursive: true).whereType<File>();
  }
}
