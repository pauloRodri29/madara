import 'app_motion.dart';

/// Velocidades de animação do app: a **única** fonte de durações.
///
/// A duração já vem multiplicada por [AppMotion.scale], então mudar a escala
/// acelera ou desacelera o app inteiro de uma vez.
///
/// Prefira os presets de [AppMotion] (`AppMotion.expand`, `.enter`…); use a
/// velocidade direto só quando nenhum preset descreve a intenção.
enum AnimationSpeed {
  /// 150 ms: feedback imediato (hover, foco, troca de cor, saída).
  fast(Duration(milliseconds: 150)),

  /// 250 ms: o padrão (expandir, girar seta, aparecer).
  normal(Duration(milliseconds: 250)),

  /// 400 ms: movimentos maiores (scroll, seções grandes, troca de página).
  slow(Duration(milliseconds: 400)),

  /// 600 ms: chamar atenção (giro completo, entrada de tela, destaque).
  emphasis(Duration(milliseconds: 600));

  const AnimationSpeed(this.base);

  /// Duração sem a escala global.
  final Duration base;

  /// Duração com a escala global ([AppMotion.scale]).
  Duration get duration => base * AppMotion.scale;
}
