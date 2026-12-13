import 'kit.dart';
import 'kit_repository.dart';
import 'madara_exception.dart';

/// Junta os kits pedidos com as dependências (transitivas), remove repetidos
/// e ordena: cada kit vem depois do que ele requer (ordem de colagem).
class KitResolver {
  KitResolver(this.repo);

  final KitRepository repo;

  /// Expande atalhos (`ui`) mantendo a ordem e sem repetir.
  List<String> expand(Iterable<String> requested) {
    final out = <String>[];
    for (final name in requested) {
      for (final n in repo.aliases[name] ?? [name]) {
        if (!out.contains(n)) out.add(n);
      }
    }
    return out;
  }

  /// Ordem topológica. Erros:
  /// - kit desconhecido;
  /// - ciclo (erro de desenvolvimento do madara);
  /// - kit não liberado, pedido direto ou como dependência (antes de gerar
  ///   qualquer coisa).
  List<Kit> resolve(Iterable<String> requested) {
    final names = expand(requested);

    final unknown = names.where((n) => !repo.kits.containsKey(n)).toList();
    if (unknown.isNotEmpty) {
      throw MadaraException(
        '✗ Kit desconhecido: ${unknown.join(', ')}.\n'
        '  Veja os kits com: madara kits',
      );
    }

    final ordered = <Kit>[];
    final done = <String>{};
    final visiting = <String>[];
    final requiredBy = <String, String>{};

    void visit(String name, String? parent) {
      if (done.contains(name)) return;
      if (visiting.contains(name)) {
        final cycle = [...visiting.sublist(visiting.indexOf(name)), name];
        throw MadaraException(
          '✗ Ciclo entre kits: ${cycle.join(' → ')} '
          '(erro de desenvolvimento do madara)',
        );
      }
      final kit = repo.kits[name];
      if (kit == null) {
        throw MadaraException(
          '✗ O kit "$parent" requer "$name", que não existe '
          '(erro de desenvolvimento do madara)',
        );
      }
      if (parent != null) requiredBy.putIfAbsent(name, () => parent);
      visiting.add(name);
      for (final dep in kit.requires) {
        visit(dep, name);
      }
      visiting.removeLast();
      done.add(name);
      ordered.add(kit);
    }

    for (final n in names) {
      visit(n, null);
    }

    final waiting = ordered.where((k) => !k.isReleased).toList();
    if (waiting.isNotEmpty) {
      final lines = waiting.map((k) {
        final via = requiredBy[k.name];
        final phase = k.phase == null ? '' : ', fase ${k.phase}';
        return '    ${k.name} (ainda não liberado$phase'
            '${via == null || names.contains(k.name) ? '' : '; requerido por $via'})';
      }).join('\n');
      final released = repo.released.map((k) => k.name).join(', ');
      throw MadaraException(
        '✗ Kits não liberados:\n$lines\n'
        '  Liberados hoje: ${released.isEmpty ? 'nenhum' : released}. '
        'Veja: madara kits',
      );
    }

    return ordered;
  }
}
