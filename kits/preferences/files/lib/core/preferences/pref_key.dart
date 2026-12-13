/// Uma chave das preferências com tipo e valor padrão.
///
/// Tipos aceitos sem adaptador do Hive: `String`, `int`, `double`, `bool` e
/// `List<String>`. Para um enum, guarde o `name` (`String`).
class PrefKey<T> {
  const PrefKey(this.name, this.defaultValue);

  /// Nome gravado no Hive. Nunca reaproveite um nome para outro conteúdo.
  final String name;
  final T defaultValue;

  @override
  String toString() => 'PrefKey<$T>($name)';
}
