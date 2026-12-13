// Testes colados em test/core/components/modal/: importam o kit por caminho
// relativo, sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../lib/core/components/modal/modal.dart';

/// App com um botão que roda [open] e guarda o resultado.
class _Harness extends StatelessWidget {
  const _Harness(this.open, {this.withKey = false});

  final Future<Object?> Function(BuildContext context) open;
  final bool withKey;

  static Object? result;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: withKey ? AppModal.navigatorKey : null,
      home: Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              onPressed: () async => result = await open(ctx),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _open(WidgetTester tester, Future<Object?> Function(BuildContext) open,
    {bool withKey = false}) async {
  _Harness.result = 'nada';
  await tester.pumpWidget(_Harness(open, withKey: withKey));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(AppComponentLabels.reset);

  const options = [
    AppModalOption(label: 'Quebra', value: 'quebra'),
    AppModalOption(label: 'Almoço', value: 'almoco'),
  ];

  testWidgets('choice: Confirmar só ativa com seleção e devolve o valor',
      (tester) async {
    await _open(tester, (ctx) => AppModal.choice<String>(
          context: ctx,
          title: 'Motivo da pausa',
          options: options,
        ));
    expect(find.text('Motivo da pausa'), findsOneWidget);

    // Sem seleção: o toque no Confirmar não fecha.
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Motivo da pausa'), findsOneWidget);

    await tester.tap(find.text('Almoço'));
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Motivo da pausa'), findsNothing);
    expect(_Harness.result, 'almoco');
  });

  testWidgets('confirm devolve true ao confirmar e false ao cancelar',
      (tester) async {
    await _open(tester,
        (ctx) => AppModal.confirm(context: ctx, title: 'Excluir?', danger: true));
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(_Harness.result, isTrue);

    await _open(tester, (ctx) => AppModal.confirm(context: ctx, title: 'Excluir?'));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(_Harness.result, isFalse);
  });

  testWidgets('select devolve a opção tocada', (tester) async {
    await _open(tester, (ctx) => AppModal.select<String>(
          context: ctx,
          title: 'Idioma',
          options: options,
        ));
    await tester.tap(find.text('Quebra'));
    await tester.pumpAndSettle();
    expect(_Harness.result, 'quebra');
  });

  testWidgets('sem context usa o navigatorKey registrado', (tester) async {
    await _open(tester, (_) => AppModal.alert(title: 'Aviso'), withKey: true);
    expect(find.text('Aviso'), findsOneWidget);
    AppModal.close();
    await tester.pumpAndSettle();
    expect(find.text('Aviso'), findsNothing);
  });

  testWidgets('labels padrão podem ser trocados', (tester) async {
    AppComponentLabels.confirm = 'Confirm';
    AppComponentLabels.cancel = 'Cancel';
    await _open(tester, (ctx) => AppModal.confirm(context: ctx, title: 'Sure?'));
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('sheet abre o frame e fecha pelo voltar', (tester) async {
    await _open(tester, (ctx) => AppModal.sheet(
          context: ctx,
          title: 'Filtros',
          showBackButton: true,
          child: const Text('conteúdo'),
        ));
    expect(find.text('conteúdo'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Filtros'), findsNothing);
  });

  testWidgets('popover abre junto ao botão e fecha com clique fora',
      (tester) async {
    await _open(tester,
        (ctx) => AppModal.popover(context: ctx, child: const Text('menu')));
    expect(find.text('menu'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
  });

  testWidgets('AppChoiceGroup sem estado: avisa a troca', (tester) async {
    String? picked;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppChoiceGroup<String>(
          options: options,
          selected: null,
          look: AppChoiceLook.card,
          columns: 2,
          onChanged: (v) => picked = v,
        ),
      ),
    ));
    await tester.tap(find.text('Quebra'));
    expect(picked, 'quebra');
  });
}
