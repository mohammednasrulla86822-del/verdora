import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const p = Palette.light;
    final text = AppTypography.textTheme(p.ink, p.inkSoft);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      cardColor: p.surface,
      dividerColor: p.border,
      colorScheme: const ColorScheme.light(
        primary: AppColors.evergreen,
        onPrimary: Color(0xFFFBF8F2),
        secondary: AppColors.terracottaLight,
        onSecondary: Color(0xFFFBF8F2),
        surface: AppColors.surfaceLight,
        onSurface: AppColors.inkLight,
        error: AppColors.clayLight,
        onError: Color(0xFFFBF8F2),
      ),
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: text.titleMedium,
      ),
      iconTheme: IconThemeData(color: p.ink),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: const [Palette.light],
    );
  }

  static ThemeData dark() {
    const p = Palette.dark;
    final text = AppTypography.textTheme(p.ink, p.inkSoft);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      cardColor: p.surface,
      dividerColor: p.border,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.evergreen,
        onPrimary: Color(0xFFF4EFE6),
        secondary: AppColors.terracottaDark,
        onSecondary: Color(0xFF0E1512),
        surface: AppColors.surfaceDark,
        onSurface: AppColors.inkDark,
        error: AppColors.clayDark,
        onError: Color(0xFF0E1512),
      ),
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: text.titleMedium,
      ),
      iconTheme: IconThemeData(color: p.ink),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: const [Palette.dark],
    );
  }
}
