/// Gerência de estado da arquitetura e dos stores de preferência.
///
/// Componentes não têm gerência de estado; só kits com `state_variants`.
enum StateManagement {
  mobx('MobX'),
  getx('GetX'),
  none('nenhuma (ChangeNotifier)');

  const StateManagement(this.label);

  final String label;

  static StateManagement? tryParse(String? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }

  /// Sugestão pelo pubspec: `mobx` → MobX, `get` → GetX, senão nenhuma.
  static StateManagement suggest(Set<String> dependencies) {
    if (dependencies.contains('mobx')) return mobx;
    if (dependencies.contains('get')) return getx;
    return none;
  }
}
