// Gerado pelo madara a partir de assets/translations/pt-BR.json.
// Depois de mudar os JSONs, rode `madara i18n sync` e substitua
// este arquivo pelo gerado em madara_kit/i18n/.
import 'package:easy_localization/easy_localization.dart';

/// Acessores tipados das traduções:
/// `Text(AppTranslations.commonConfirm)`.
abstract final class AppTranslations {
  /// Todas as chaves dos JSONs (o teste do kit confere cada idioma).
  static const List<String> keys = [
    'common.cancel',
    'common.close',
    'common.confirm',
  ];

  /// Cancelar
  static String get commonCancel => 'common.cancel'.tr();

  /// Fechar
  static String get commonClose => 'common.close'.tr();

  /// Confirmar
  static String get commonConfirm => 'common.confirm'.tr();
}
