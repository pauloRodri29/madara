export 'font_store.dart';

/// Família da fonte do app (flag `--font` na geração). Declare os arquivos
/// dela no `pubspec.yaml` (veja o README do kit); sem isso, o Flutter usa a
/// fonte padrão da plataforma.
const String appFontFamily = 'Roboto';

/// Fontes que o usuário pode escolher. Salva pelo `name` nas preferências.
///
/// Para oferecer outra fonte: declare a família no `pubspec.yaml` e adicione
/// uma linha aqui (ex.: `inter('Inter')`).
enum AppFont {
  /// A fonte do app ([appFontFamily]).
  brand(appFontFamily),

  /// A fonte padrão da plataforma.
  system(null);

  const AppFont(this.family);

  /// Nome da família no `pubspec.yaml`; `null` = padrão da plataforma.
  final String? family;

  /// Nome para mostrar numa lista de escolha.
  String get label => family ?? 'Sistema';

  /// Padrão quando não há nada salvo.
  static const AppFont fallback = brand;

  /// A fonte de [name], ou [fallback] se o nome não existe.
  static AppFont fromName(String? name) {
    for (final f in values) {
      if (f.name == name) return f;
    }
    return fallback;
  }
}
