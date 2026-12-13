import 'dart:io';

import 'package:madara/commands/madara_command_runner.dart';
import 'package:madara/engine/feature.dart';
import 'package:madara/engine/kit_repository.dart';
import 'package:madara/engine/madara_exception.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('nome da feature', () {
    test('aceita as formas comuns e gera todas', () {
      for (final raw in [
        'order_item',
        'orderItem',
        'OrderItem',
        'order-item'
      ]) {
        final n = featureNameFrom(raw);
        expect(n.snake, 'order_item', reason: raw);
        expect(n.camel, 'orderItem');
        expect(n.pascal, 'OrderItem');
        expect(n.kebab, 'order-item');
        expect(n.label, 'Order item');
      }
      expect(featureNameFrom('pedidos').pascal, 'Pedidos');
      expect(featureNameFrom('item2').pascal, 'Item2');
    });

    test('recusa nomes inválidos ou reservados', () {
      for (final bad in ['1abc', 'a b', 'pedidos!', 'class', 'core', '']) {
        expect(() => featureNameFrom(bad), throwsA(isA<MadaraException>()),
            reason: bad);
      }
    });

    test('apply troca as cinco formas do modelo', () {
      final n = featureNameFrom('order_item');
      expect(
        n.apply('SampleItemPage sampleItem sample_item.dart '
            "'/sample-item' 'Sample item'"),
        "OrderItemPage orderItem order_item.dart '/order-item' 'Order item'",
      );
    });
  });

  test('o modelo só usa o nome nas cinco formas conhecidas', () {
    final dir = Directory(p.join(madaraRoot.path, 'kits/arch/feature'));
    const forms = [
      'Sample item',
      'SampleItem',
      'sampleItem',
      'sample_item',
      'sample-item'
    ];
    for (final f in dir.listSync(recursive: true).whereType<File>()) {
      var text =
          '${p.relative(f.path, from: dir.path)}\n${f.readAsStringSync()}';
      for (final form in forms) {
        text = text.replaceAll(form, '');
      }
      expect(text.toLowerCase().contains('sample'), isFalse,
          reason: '${f.path}: "sample" fora das formas conhecidas');
    }
  });

  group('madara create feature', () {
    late FakeConsole console;

    Future<int> madara(List<String> args, {required Directory cwd}) =>
        MadaraCommandRunner(MadaraContext(
          console: console,
          processRunner: FakeRunner(),
          cwd: cwd,
          loadRepo: () async => KitRepository.load(madaraRoot),
        )).execute(args);

    setUp(() => console = FakeConsole());

    String read(Directory app, String rel) =>
        File(p.join(app.path, 'madara_kit', rel)).readAsStringSync();

    test('gera a feature com o nome trocado em caminhos e conteúdo', () async {
      final app = flutterProject(tempDir());
      final code = await madara([
        'create', 'feature', 'orderItem', '--state', 'none', //
        '--yes', '--no-install',
      ], cwd: app);
      expect(code, 0, reason: console.errors.toString());

      final root = Directory(p.join(app.path, 'madara_kit/feature_order_item'));
      final files = root
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) =>
              p.posix.joinAll(p.split(p.relative(f.path, from: root.path))))
          .toList();
      expect(files, contains('lib/features/order_item/order_item_module.dart'));
      expect(files,
          contains('test/features/order_item/order_item_page_test.dart'));
      for (final f in files) {
        expect(read(app, 'feature_order_item/$f').toLowerCase(),
            isNot(contains('sample')),
            reason: f);
      }

      final page = read(app,
          'feature_order_item/lib/features/order_item/presentation/order_item_page.dart');
      expect(page, contains('class OrderItemPage extends StatefulWidget'));
      expect(page, contains("static const String path = '/order-item';"));
      expect(page, contains('ListenableBuilder'));

      final readme = read(app, 'feature_order_item/README.md');
      expect(readme, contains('# Feature order_item'));
      expect(readme, contains('late final OrderItemModule orderItem'));
      expect(readme, isNot(contains('setupInjection')));
      expect(read(app, 'README.md'), contains('feature_order_item'));
      expect(read(app, 'madara.yaml'), contains('feature_order_item'));
    });

    test('sem --state usa a gerência já gravada no madara.yaml', () async {
      final app = flutterProject(tempDir());
      await madara(
          ['create', 'arch', '--state', 'getx', '--yes', '--no-install'],
          cwd: app);
      console = FakeConsole();
      expect(
          await madara(
              ['create', 'feature', 'pedidos', '--yes', '--no-install'],
              cwd: app),
          0,
          reason: console.errors.toString());
      expect(
          read(app,
              'feature_pedidos/lib/features/pedidos/presentation/pedidos_controller.dart'),
          contains('GetxController'));
    });

    test('sem nome, ou com nome a mais: erro de uso (64)', () async {
      final app = flutterProject(tempDir());
      expect(await madara(['create', 'feature'], cwd: app), 64);
      expect(await madara(['create', 'feature', 'a', 'b'], cwd: app), 64);
      expect(
          console.errors.toString(), contains('madara create feature <nome>'));
    });

    test('nome inválido: código 1 sem criar nada', () async {
      final app = flutterProject(tempDir());
      expect(
          await madara(
              ['create', 'feature', 'class', '--state', 'none', '--yes'],
              cwd: app),
          1);
      expect(Directory(p.join(app.path, 'madara_kit')).existsSync(), isFalse);
    });
  });
}
