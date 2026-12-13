import 'package:madara/engine/kit_resolver.dart';
import 'package:madara/engine/madara_exception.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  KitResolver resolver(Map<String, String> kits, {String aliases = ''}) =>
      KitResolver(fakeRepo(tempDir(), kits, aliases: aliases));

  const released = 'status: released\n';

  test('ordena dependências antes de quem requer', () {
    final r = resolver({
      'a': '${released}requires: [b, c]',
      'b': '${released}requires: [c]',
      'c': released,
    });
    expect(r.resolve(['a']).map((k) => k.name), ['c', 'b', 'a']);
  });

  test('remove repetidos (pedidos e transitivos)', () {
    final r = resolver({
      'a': '${released}requires: [c]',
      'b': '${released}requires: [c]',
      'c': released,
    });
    expect(r.resolve(['a', 'b', 'a', 'c']).map((k) => k.name), ['c', 'a', 'b']);
  });

  test('expande atalhos', () {
    final r =
        resolver({'a': released, 'b': released}, aliases: 'pacote: [a, b]');
    expect(r.resolve(['pacote', 'a']).map((k) => k.name), ['a', 'b']);
  });

  test('ciclo é erro de desenvolvimento', () {
    final r = resolver({
      'a': '${released}requires: [b]',
      'b': '${released}requires: [a]',
    });
    expect(
      () => r.resolve(['a']),
      throwsA(isA<MadaraException>().having((e) => e.message, 'message',
          allOf(contains('Ciclo'), contains('a → b → a')))),
    );
  });

  test('kit desconhecido é erro', () {
    final r = resolver({'a': released});
    expect(
        () => r.resolve(['zzz']),
        throwsA(isA<MadaraException>()
            .having((e) => e.message, 'message', contains('zzz'))));
  });

  test('kit não liberado pedido direto é erro', () {
    final r = resolver({'a': released, 'w': 'status: waiting\nphase: 6'});
    expect(
      () => r.resolve(['w']),
      throwsA(isA<MadaraException>().having(
          (e) => e.message,
          'message',
          allOf(contains('w (ainda não liberado, fase 6)'),
              contains('Liberados hoje: a')))),
    );
  });

  test('kit não liberado como dependência é erro e diz quem requer', () {
    final r =
        resolver({'a': '${released}requires: [w]', 'w': 'status: waiting'});
    expect(
      () => r.resolve(['a']),
      throwsA(isA<MadaraException>()
          .having((e) => e.message, 'message', contains('requerido por a'))),
    );
  });
}
