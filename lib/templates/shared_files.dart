/// Files shared between Simple and Clean architecture templates.
/// Includes: theme system, fonts, extensions, utils and UI components.
const sharedCoreFiles = <(String, String)>[
  // ── theme/i_app_theme.dart ────────────────────────────────────────────────
  (
    'app/core/theme/i_app_theme.dart',
    '''import 'package:flutter/material.dart';

abstract interface class IAppTheme {
  ColorScheme get colorScheme;
  TextTheme get textTheme;
  List<ThemeExtension<dynamic>> get extensions;
  ThemeData toThemeData();
}
''',
  ),

  // ── theme/theme_custom.dart ───────────────────────────────────────────────
  (
    'app/core/theme/theme_custom.dart',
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
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? info,
    Color? onInfo,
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

  // ── theme/app_theme_light.dart ────────────────────────────────────────────
  (
    'app/core/theme/app_theme_light.dart',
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
        errorContainer: Color(0xFFF9DEDC),
        onErrorContainer: Color(0xFF410E0B),
        surface: Color(0xFFFFFBFE),
        onSurface: Color(0xFF1C1B1F),
        surfaceContainerHighest: Color(0xFFE7E0EC),
        onSurfaceVariant: Color(0xFF49454F),
        outline: Color(0xFF79747E),
        outlineVariant: Color(0xFFCAC4D0),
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

  // ── theme/app_theme_dark.dart ─────────────────────────────────────────────
  (
    'app/core/theme/app_theme_dark.dart',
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
        secondaryContainer: Color(0xFF4A4458),
        onSecondaryContainer: Color(0xFFE8DEF8),
        error: Color(0xFFF2B8B5),
        onError: Color(0xFF601410),
        errorContainer: Color(0xFF8C1D18),
        onErrorContainer: Color(0xFFF9DEDC),
        surface: Color(0xFF1C1B1F),
        onSurface: Color(0xFFE6E1E5),
        surfaceContainerHighest: Color(0xFF49454F),
        onSurfaceVariant: Color(0xFFCAC4D0),
        outline: Color(0xFF938F99),
        outlineVariant: Color(0xFF49454F),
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

  // ── theme/app_theme.dart ──────────────────────────────────────────────────
  (
    'app/core/theme/app_theme.dart',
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

  // ── fonts/app_fonts.dart ──────────────────────────────────────────────────
  (
    'app/core/fonts/app_fonts.dart',
    '''abstract class AppFonts {
  AppFonts._();
  static const family = 'Roboto';
}
''',
  ),

  // ── fonts/app_text_styles.dart ────────────────────────────────────────────
  (
    'app/core/fonts/app_text_styles.dart',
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

  // ── shared/extensions/string_extension.dart ───────────────────────────────
  (
    'app/shared/extensions/string_extension.dart',
    r'''extension StringExtension on String {
  String get capitalize =>
      isEmpty ? this : this[0].toUpperCase() + substring(1);

  bool get isValidEmail =>
      RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$').hasMatch(this);

  bool get isBlank => trim().isEmpty;
}
''',
  ),

  // ── shared/extensions/context_extension.dart ─────────────────────────────
  (
    'app/shared/extensions/context_extension.dart',
    '''import 'package:flutter/material.dart';
import '../../../app/core/theme/theme_custom.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ThemeCustom get custom => Theme.of(this).extension<ThemeCustom>()!;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
''',
  ),

  // ── shared/utils/date_utils.dart ──────────────────────────────────────────
  (
    'app/shared/utils/date_utils.dart',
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

  // ── shared/components/app_button.dart ────────────────────────────────────
  (
    'app/shared/components/app_button.dart',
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

  // ── shared/components/app_loading.dart ───────────────────────────────────
  (
    'app/shared/components/app_loading.dart',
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

  // ── shared/components/app_text_field.dart ─────────────────────────────────
  (
    'app/shared/components/app_text_field.dart',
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

  // ── core/routes/app_routes.dart (apenas constantes — agnóstico ao SM) ────
  (
    'app/core/routes/app_routes.dart',
    '''abstract class AppRoutes {
  AppRoutes._();
  static const home = '/home';
  static const auth = '/auth';
}
''',
  ),
];
