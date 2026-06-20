enum ModuleType {
  routes,
  theme,
  colors,
  fonts,
  extensions,
  components,
  utils,
  services,
  config;

  int get number => index + 1;

  String get label => switch (this) {
        routes => 'Sistema de rotas',
        theme => 'Sistema de tema',
        colors => 'AppColors',
        fonts => 'Fontes',
        extensions => 'Extensions',
        components => 'Componentes de UI',
        utils => 'Utils',
        services => 'Base de serviços',
        config => 'Sistema de configuração',
      };

  List<(String, String)> get files => switch (this) {
        routes => _routesFiles,
        theme => _themeFiles,
        colors => _colorsFiles,
        fonts => _fontsFiles,
        extensions => _extensionsFiles,
        components => _componentsFiles,
        utils => _utilsFiles,
        services => _servicesFiles,
        config => _configFiles,
      };
}

// ── 1) Routes ──────────────────────────────────────────────────────────────────

const _routesFiles = [
  (
    'routes/app_routes.dart',
    '''abstract class AppRoutes {
  AppRoutes._();
  static const home = '/home';
  static const auth = '/auth';
}
''',
  ),
  (
    'routes/app_router.dart',
    '''import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_routes.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('Home')),
      ),
    ),
    GoRoute(
      path: AppRoutes.auth,
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('Auth')),
      ),
    ),
  ],
);
''',
  ),
];

// ── 2) Theme ───────────────────────────────────────────────────────────────────

const _themeFiles = [
  (
    'theme/i_app_theme.dart',
    '''import 'package:flutter/material.dart';

abstract interface class IAppTheme {
  ColorScheme get colorScheme;
  TextTheme get textTheme;
  List<ThemeExtension<dynamic>> get extensions;
  ThemeData toThemeData();
}
''',
  ),
  (
    'theme/theme_custom.dart',
    '''import 'package:flutter/material.dart';

@immutable
class ThemeCustom extends ThemeExtension<ThemeCustom> {
  const ThemeCustom({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.info,
    required this.onInfo,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color info;
  final Color onInfo;

  static const light = ThemeCustom(
    success: Color(0xFF2E7D32),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFF57C00),
    onWarning: Color(0xFFFFFFFF),
    info: Color(0xFF0288D1),
    onInfo: Color(0xFFFFFFFF),
  );

  static const dark = ThemeCustom(
    success: Color(0xFF81C784),
    onSuccess: Color(0xFF1B5E20),
    warning: Color(0xFFFFB74D),
    onWarning: Color(0xFF4E2600),
    info: Color(0xFF4FC3F7),
    onInfo: Color(0xFF01314A),
  );

  @override
  ThemeCustom copyWith({
    Color? success, Color? onSuccess,
    Color? warning, Color? onWarning,
    Color? info, Color? onInfo,
  }) =>
      ThemeCustom(
        success: success ?? this.success,
        onSuccess: onSuccess ?? this.onSuccess,
        warning: warning ?? this.warning,
        onWarning: onWarning ?? this.onWarning,
        info: info ?? this.info,
        onInfo: onInfo ?? this.onInfo,
      );

  @override
  ThemeCustom lerp(ThemeCustom? other, double t) {
    if (other == null) return this;
    return ThemeCustom(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
    );
  }
}

extension ThemeCustomContext on BuildContext {
  ThemeCustom get custom => Theme.of(this).extension<ThemeCustom>()!;
}
''',
  ),
  (
    'theme/app_theme_light.dart',
    '''import 'package:flutter/material.dart';
import 'i_app_theme.dart';
import 'theme_custom.dart';

class AppThemeLight implements IAppTheme {
  const AppThemeLight();

  @override
  ColorScheme get colorScheme => const ColorScheme.light(
        primary: Color(0xFF6750A4),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFEADDFF),
        onPrimaryContainer: Color(0xFF21005D),
        secondary: Color(0xFF625B71),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFE8DEF8),
        onSecondaryContainer: Color(0xFF1D192B),
        error: Color(0xFFB3261E),
        onError: Color(0xFFFFFFFF),
        surface: Color(0xFFFFFBFE),
        onSurface: Color(0xFF1C1B1F),
        outline: Color(0xFF79747E),
      );

  @override
  TextTheme get textTheme => const TextTheme();

  @override
  List<ThemeExtension<dynamic>> get extensions => [ThemeCustom.light];

  @override
  ThemeData toThemeData() => ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        textTheme: textTheme,
        extensions: extensions,
      );
}
''',
  ),
  (
    'theme/app_theme_dark.dart',
    '''import 'package:flutter/material.dart';
import 'i_app_theme.dart';
import 'theme_custom.dart';

class AppThemeDark implements IAppTheme {
  const AppThemeDark();

  @override
  ColorScheme get colorScheme => const ColorScheme.dark(
        primary: Color(0xFFD0BCFF),
        onPrimary: Color(0xFF381E72),
        primaryContainer: Color(0xFF4F378B),
        onPrimaryContainer: Color(0xFFEADDFF),
        secondary: Color(0xFFCCC2DC),
        onSecondary: Color(0xFF332D41),
        error: Color(0xFFF2B8B5),
        onError: Color(0xFF601410),
        surface: Color(0xFF1C1B1F),
        onSurface: Color(0xFFE6E1E5),
        outline: Color(0xFF938F99),
      );

  @override
  TextTheme get textTheme => const TextTheme();

  @override
  List<ThemeExtension<dynamic>> get extensions => [ThemeCustom.dark];

  @override
  ThemeData toThemeData() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        textTheme: textTheme,
        extensions: extensions,
      );
}
''',
  ),
  (
    'theme/app_theme.dart',
    '''import 'package:flutter/material.dart';
import 'app_theme_dark.dart';
import 'app_theme_light.dart';

abstract class AppTheme {
  AppTheme._();
  static ThemeData get light => const AppThemeLight().toThemeData();
  static ThemeData get dark => const AppThemeDark().toThemeData();
}
''',
  ),
];

// ── 3) AppColors (paleta-fonte — consumida pelos temas) ────────────────────────

const _colorsFiles = [
  (
    'colors/app_colors.dart',
    '''import 'package:flutter/material.dart';

abstract class AppColors {
  AppColors._();

  // Primárias
  static const purple80 = Color(0xFFD0BCFF);
  static const purple40 = Color(0xFF6750A4);
  static const purpleContainer = Color(0xFFEADDFF);

  // Secundárias
  static const mauve80 = Color(0xFFCCC2DC);
  static const mauve40 = Color(0xFF625B71);

  // Superfície
  static const surface = Color(0xFFFFFBFE);
  static const surfaceDark = Color(0xFF1C1B1F);
  static const onSurface = Color(0xFF1C1B1F);
  static const onSurfaceDark = Color(0xFFE6E1E5);

  // Erro
  static const error = Color(0xFFB3261E);
  static const onError = Color(0xFFFFFFFF);

  // Semânticas
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF57C00);
  static const info = Color(0xFF0288D1);
}
''',
  ),
];

// ── 4) Fonts ───────────────────────────────────────────────────────────────────

const _fontsFiles = [
  (
    'fonts/app_fonts.dart',
    '''abstract class AppFonts {
  AppFonts._();
  static const family = 'Roboto';
}
''',
  ),
  (
    'fonts/app_text_styles.dart',
    '''import 'package:flutter/material.dart';
import 'app_fonts.dart';

abstract class AppTextStyles {
  static const heading1 = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );
  static const heading2 = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );
  static const bodySmall = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );
  static const label = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );
  static const caption = TextStyle(
    fontFamily: AppFonts.family,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
}
''',
  ),
];

// ── 5) Extensions ──────────────────────────────────────────────────────────────

const _extensionsFiles = [
  (
    'extensions/string_extension.dart',
    r'''extension StringExtension on String {
  String get capitalize =>
      isEmpty ? this : this[0].toUpperCase() + substring(1);

  bool get isValidEmail =>
      RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$').hasMatch(this);

  bool get isBlank => trim().isEmpty;

  String get removeSpaces => replaceAll(' ', '');
}
''',
  ),
  (
    'extensions/context_extension.dart',
    '''import 'package:flutter/material.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
''',
  ),
  (
    'extensions/num_extension.dart',
    r'''extension NumExtension on num {
  bool get isPositive => this > 0;
  bool get isNegative => this < 0;
  String toDecimal([int places = 2]) => toStringAsFixed(places);
}
''',
  ),
];

// ── 6) UI Components ───────────────────────────────────────────────────────────

const _componentsFiles = [
  (
    'components/app_button.dart',
    '''import 'package:flutter/material.dart';

enum AppButtonVariant { filled, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    this.expand = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);

    final effectivePress = (isLoading || onPressed == null) ? null : onPressed;

    final Widget btn = switch (variant) {
      AppButtonVariant.filled => icon != null
          ? ElevatedButton.icon(
              onPressed: effectivePress, icon: icon!, label: child)
          : ElevatedButton(onPressed: effectivePress, child: child),
      AppButtonVariant.outlined => icon != null
          ? OutlinedButton.icon(
              onPressed: effectivePress, icon: icon!, label: child)
          : OutlinedButton(onPressed: effectivePress, child: child),
      AppButtonVariant.text => icon != null
          ? TextButton.icon(
              onPressed: effectivePress, icon: icon!, label: child)
          : TextButton(onPressed: effectivePress, child: child),
    };

    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}
''',
  ),
  (
    'components/app_loading.dart',
    '''import 'package:flutter/material.dart';

class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Center(child: CircularProgressIndicator(color: color));
}
''',
  ),
  (
    'components/app_text_field.dart',
    '''import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          border: const OutlineInputBorder(),
        ),
      );
}
''',
  ),
];

// ── 7) Utils ───────────────────────────────────────────────────────────────────

const _utilsFiles = [
  (
    'utils/app_utils.dart',
    r'''import 'package:flutter/material.dart';

abstract class AppUtils {
  AppUtils._();

  // Validação delegada à StringExtension para evitar duplicação.
  static bool isValidEmail(String email) =>
      RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$').hasMatch(email);

  static String formatCurrency(double value, {String symbol = 'R$'}) =>
      '$symbol ${value.toStringAsFixed(2)}';

  static void hideKeyboard(BuildContext context) =>
      FocusScope.of(context).unfocus();
}
''',
  ),
  (
    'utils/date_utils.dart',
    r'''class AppDateUtils {
  AppDateUtils._();

  static String format(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  static String formatWithTime(DateTime date) {
    final base = format(date);
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$base $h:$min';
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
''',
  ),
];

// ── 8) Services base ───────────────────────────────────────────────────────────

const _servicesFiles = [
  (
    'services/api_service.dart',
    '''abstract interface class ApiService {
  Future<Map<String, dynamic>> get(String path);

  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
  });

  Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
  });

  Future<void> delete(String path);
}
''',
  ),
  (
    'services/storage_service.dart',
    '''abstract interface class StorageService {
  Future<void> save(String key, String value);
  Future<String?> get(String key);
  Future<void> remove(String key);
  Future<void> clear();
}
''',
  ),
];

// ── 9) Config system ───────────────────────────────────────────────────────────

const _configFiles = [
  (
    'config/app_config.dart',
    '''abstract class AppConfig {
  AppConfig._();
  static const appName = 'MyApp';
  static const appVersion = '1.0.0';
  static const apiBaseUrl = 'https://api.example.com';
  static const apiTimeout = Duration(seconds: 30);
}
''',
  ),
  (
    'config/env_config.dart',
    r'''import 'dart:io';

abstract class EnvConfig {
  EnvConfig._();

  static String get(String key, {String fallback = ''}) =>
      Platform.environment[key] ?? fallback;

  static bool getBool(String key, {bool fallback = false}) {
    final val = get(key).toLowerCase();
    if (val == 'true' || val == '1') return true;
    if (val == 'false' || val == '0') return false;
    return fallback;
  }
}
''',
  ),
];
