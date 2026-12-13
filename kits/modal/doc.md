# Kit modal

## 1. O que é

O ponto único para abrir modais: `AppModal`. Cobre dialog, bottom sheet e popover, além dos prontos de confirmar, aviso, lista de opções e escolha com Confirmar. Todos usam o mesmo visual (`AppModalFrame`) e devolvem um `Future` com o resultado. Vem também com `AppChoiceGroup` (grupo de opções sem estado) e `AppComponentLabels` (os textos dos botões padrão).

## 2. Copiar e colar

| De | Para |
|---|---|
| `modal/lib/core/components/modal/` | `lib/core/components/modal/` |
| `modal/test/core/components/modal/` | `test/core/components/modal/` |

- Requer `colors`, `text`, `motion` e `button` colados antes.
- Opcional, para abrir modais **sem** `context` (de stores e serviços): registre a chave no `MaterialApp`:

```dart
MaterialApp(navigatorKey: AppModal.navigatorKey, ...)
```

Se o app já tem uma chave própria, use-a: `AppModal.navigatorKey = minhaChave;` no início do app.

- Textos em outro idioma: troque os padrões no início do app (e quando o idioma mudar):

```dart
AppComponentLabels.confirm = 'Confirm';
AppComponentLabels.cancel = 'Cancel';
```

## 3. Como usar

```dart
import 'core/components/modal/modal.dart';

// Decisão
if (await AppModal.confirm(context: context, title: 'Excluir pedido?', danger: true)) { ... }

// Aviso
await AppModal.alert(context: context, title: 'Salvo', subtitle: 'O pedido foi enviado.');

// Escolha com Confirmar (só ativa com seleção)
final motivo = await AppModal.choice<String>(
  context: context,
  title: 'Motivo da pausa',
  options: const [
    AppModalOption(label: 'Almoço', value: 'almoco'),
    AppModalOption(label: 'Manutenção', value: 'manutencao'),
  ],
  tone: AppTone.warning,
);

// Lista: devolve no toque
final idioma = await AppModal.select<String>(context: context, title: 'Idioma', options: [...]);

// Conteúdo livre no visual padrão
await AppModal.dialog(
  context: context,
  title: 'Detalhes',
  child: const DetalhesPedido(),
  size: const AppModalSize(minWidth: 400, maxWidth: 700),
  actions: [AppButton.text(label: 'Fechar', onTap: () => AppModal.close(null, context))],
);
await AppModal.sheet(context: context, title: 'Filtros', child: const Filtros());

// Modal próprio, com estado
final item = await AppModal.custom<Item>(const SelecionarItemModal(), context: context);

// Balão colado no botão (o context precisa ser o do botão)
Builder(builder: (ctx) => AppButton.icon(
  icon: const AppButtonIcon.material(Icons.more_vert),
  onTap: () => AppModal.popover(context: ctx, child: const MenuAcoes()),
))
```

Dentro de um modal próprio, use `AppModalFrame` para manter o visual, e `AppChoiceGroup` para opções:

```dart
AppModalFrame(
  title: 'Escolha o local',
  showBackButton: true,
  child: AppChoiceGroup<String>(
    options: opcoes,
    selected: local,
    look: AppChoiceLook.card,
    columns: 2,
    onChanged: (v) => setState(() => local = v),
  ),
  actions: [AppButton.text(label: 'OK', onTap: () => Navigator.pop(context, local))],
)
```

## 4. Ajuste seguro (tokens)

| Arquivo | Valor | Efeito |
|---|---|---|
| `lib/core/components/modal/app_modal_type.dart` | `AppModalSize.dialog` (largura 600) e `.popover` (até 360) | tamanho padrão dos modais |
| `lib/core/components/modal/app_modal_frame.dart` | `padding` (32) e espaçamentos | respiro interno |
| `lib/core/components/modal/app_component_labels.dart` | textos padrão | botões Confirmar, Cancelar, OK e o texto de lista vazia |

Animação de abertura e fechamento: `AppMotion.modal`, `.modalExit` e `.popover` no kit `motion`.

## 5. Por sua conta (estrutura)

- `app_modal.dart`: como cada tipo abre (`showDialog`, `showModalBottomSheet`, rota do popover) e o `navigatorKey`.
- `app_modal_popover.dart`: posicionamento (embaixo ou em cima, sem sair da tela) e fechamento por clique ou mouse fora.
- `app_modal_choice.dart`: `AppChoiceGroup`, `AppChoiceModal` e os visuais `chip` e `card`.
- `modal.dart`: o barrel.
