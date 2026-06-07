import 'package:flutter/material.dart';

/// Evergreen & Ember palette — 60/30/10 (warm neutral / green structure / ember accent).
class AppColors {
  AppColors._();

  // ── Light ────────────────────────────────────────────────────────────────
  static const Color bgLight = Color(0xFFFBF8F2);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceAltLight = Color(0xFFF2ECE0);
  static const Color borderLight = Color(0xFFE6DECF);

  // ── Dark ─────────────────────────────────────────────────────────────────
  static const Color bgDark = Color(0xFF0E1512);
  static const Color surfaceDark = Color(0xFF16201B);
  static const Color surfaceAltDark = Color(0xFF1E2A22);
  static const Color borderDark = Color(0xFF26332B);

  // ── Brand greens (same on both) ──────────────────────────────────────────
  static const Color evergreen = Color(0xFF1B4332);
  static const Color fernLight = Color(0xFF2D6A4F);
  static const Color fernDark = Color(0xFF40916C);
  static const Color sageLight = Color(0xFFCFE1C7);
  static const Color sageDark = Color(0xFF2E4A38);

  // ── Ember accents ────────────────────────────────────────────────────────
  static const Color terracottaLight = Color(0xFFC75D3C);
  static const Color terracottaDark = Color(0xFFE07A55);
  static const Color honeyLight = Color(0xFFD99A2B);
  static const Color honeyDark = Color(0xFFE8B44A);

  // ── Ink ──────────────────────────────────────────────────────────────────
  static const Color inkLight = Color(0xFF221F1A);
  static const Color inkDark = Color(0xFFF4EFE6);
  static const Color inkSoftLight = Color(0xFF6B6358);
  static const Color inkSoftDark = Color(0xFFA9B7AC);
  static const Color inkMutedLight = Color(0xFF9A9384);
  static const Color inkMutedDark = Color(0xFF5E6E62);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color freshGreenLight = Color(0xFF2E7D32);
  static const Color freshGreenDark = Color(0xFF52B788);
  static const Color clayLight = Color(0xFFC44536);
  static const Color clayDark = Color(0xFFE5634D);

  // ── Gradients ────────────────────────────────────────────────────────────

  /// Light editorial wash — warm cream → soft sage. Used at the top of
  /// onboarding, splash, login, signup in light theme.
  static const LinearGradient heroWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2ECE0), Color(0xFFE8EFE2), Color(0xFFFBF8F2)],
  );

  /// Dark counterpart — deep forest → app bg. Visually parallel to
  /// [heroWash] but stays inside the dark palette.
  static const LinearGradient heroWashDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E2A22), Color(0xFF16201B), Color(0xFF0E1512)],
  );

  static const LinearGradient emberCta = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC75D3C), Color(0xFFD99A2B)],
  );

  static const LinearGradient forestDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14352A), Color(0xFF1B4332)],
  );
}

extension HeroWashX on BuildContext {
  /// Picks the appropriate hero gradient for the current theme brightness.
  LinearGradient get heroWashGradient =>
      Theme.of(this).brightness == Brightness.dark
          ? AppColors.heroWashDark
          : AppColors.heroWash;
}

/// Semantic accessor used by widgets so a single `BuildContext` reads
/// the right color regardless of brightness.
extension PaletteX on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
}

@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.evergreen,
    required this.fern,
    required this.sage,
    required this.terracotta,
    required this.honey,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.freshGreen,
    required this.clay,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color evergreen;
  final Color fern;
  final Color sage;
  final Color terracotta;
  final Color honey;
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;
  final Color freshGreen;
  final Color clay;

  static const Palette light = Palette(
    bg: AppColors.bgLight,
    surface: AppColors.surfaceLight,
    surfaceAlt: AppColors.surfaceAltLight,
    border: AppColors.borderLight,
    evergreen: AppColors.evergreen,
    fern: AppColors.fernLight,
    sage: AppColors.sageLight,
    terracotta: AppColors.terracottaLight,
    honey: AppColors.honeyLight,
    ink: AppColors.inkLight,
    inkSoft: AppColors.inkSoftLight,
    inkMuted: AppColors.inkMutedLight,
    freshGreen: AppColors.freshGreenLight,
    clay: AppColors.clayLight,
  );

  static const Palette dark = Palette(
    bg: AppColors.bgDark,
    surface: AppColors.surfaceDark,
    surfaceAlt: AppColors.surfaceAltDark,
    border: AppColors.borderDark,
    evergreen: AppColors.evergreen,
    fern: AppColors.fernDark,
    sage: AppColors.sageDark,
    terracotta: AppColors.terracottaDark,
    honey: AppColors.honeyDark,
    ink: AppColors.inkDark,
    inkSoft: AppColors.inkSoftDark,
    inkMuted: AppColors.inkMutedDark,
    freshGreen: AppColors.freshGreenDark,
    clay: AppColors.clayDark,
  );

  @override
  Palette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? evergreen,
    Color? fern,
    Color? sage,
    Color? terracotta,
    Color? honey,
    Color? ink,
    Color? inkSoft,
    Color? inkMuted,
    Color? freshGreen,
    Color? clay,
  }) => Palette(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    border: border ?? this.border,
    evergreen: evergreen ?? this.evergreen,
    fern: fern ?? this.fern,
    sage: sage ?? this.sage,
    terracotta: terracotta ?? this.terracotta,
    honey: honey ?? this.honey,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkMuted: inkMuted ?? this.inkMuted,
    freshGreen: freshGreen ?? this.freshGreen,
    clay: clay ?? this.clay,
  );

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    return Palette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      evergreen: Color.lerp(evergreen, other.evergreen, t)!,
      fern: Color.lerp(fern, other.fern, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      honey: Color.lerp(honey, other.honey, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      freshGreen: Color.lerp(freshGreen, other.freshGreen, t)!,
      clay: Color.lerp(clay, other.clay, t)!,
    );
  }
}
