import 'package:flutter/material.dart';

/// Brand and semantic color tokens matching the KeepYourPhoto web palette.
abstract final class AppBrandColors {
  static const Color primary = Color(0xFFF4623A);
  static const Color secondary = Color(0xFF26A69A);
  static const Color accent = Color(0xFF9C27B0);
  static const Color dark = Color(0xFF1D1D1D);
  static const Color positive = Color(0xFF21BA45);
  static const Color negative = Color(0xFFC10015);
  static const Color info = Color(0xFF31CCEC);
  static const Color warning = Color(0xFFF2C037);
}

/// Custom semantic colors exposed via [ThemeExtension].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.positive,
    required this.negative,
    required this.info,
    required this.warning,
  });

  static const AppSemanticColors standard = AppSemanticColors(
    positive: AppBrandColors.positive,
    negative: AppBrandColors.negative,
    info: AppBrandColors.info,
    warning: AppBrandColors.warning,
  );

  final Color positive;
  final Color negative;
  final Color info;
  final Color warning;

  @override
  AppSemanticColors copyWith({
    Color? positive,
    Color? negative,
    Color? info,
    Color? warning,
  }) {
    return AppSemanticColors(
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      info: info ?? this.info,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      positive: Color.lerp(positive, other.positive, t) ?? positive,
      negative: Color.lerp(negative, other.negative, t) ?? negative,
      info: Color.lerp(info, other.info, t) ?? info,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}

/// Material 3 themes for KeepYourPhoto aligned with the web brand palette.
abstract final class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppBrandColors.primary,
      brightness: Brightness.light,
      primary: AppBrandColors.primary,
      onPrimary: Colors.white,
      secondary: AppBrandColors.secondary,
      onSecondary: Colors.white,
      tertiary: AppBrandColors.accent,
      onTertiary: Colors.white,
      error: AppBrandColors.negative,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppSemanticColors.standard,
      ],
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppBrandColors.primary,
      brightness: Brightness.dark,
      primary: AppBrandColors.primary,
      onPrimary: Colors.white,
      secondary: AppBrandColors.secondary,
      onSecondary: Colors.white,
      tertiary: AppBrandColors.accent,
      onTertiary: Colors.white,
      error: AppBrandColors.negative,
      onError: Colors.white,
      surface: AppBrandColors.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppBrandColors.dark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppBrandColors.dark,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppSemanticColors.standard,
      ],
    );
  }
}
