import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens for Saanjh Care.
///
/// People with dementia need high contrast without the glare of pure black or
/// pure white, low-arousal warm surfaces, and no alarming saturated red. Every
/// foreground/background pair used for text is >= 4.5:1 (WCAG AA); see
/// `test/theme/color_contrast_test.dart`.
///
/// A few brief values were darkened to reach AA while keeping the same hue:
/// primary.500 #4E7F8C -> #456F7A, accent.500 #D69A4E -> #8C5A1F,
/// warning.500 #C47A5E -> #9E5941, danger.500 #B85C4A -> #A54E3D,
/// success.500 #5E8A5E -> #4C704C, support.sage #7A9471 -> #819B78.
abstract final class AppColors {
  // Surfaces
  static const Color bgBase = Color(0xFFFAF6EF);
  static const Color bgRaised = Color(0xFFFFFFFF);
  static const Color bgSunken = Color(0xFFF0EADF);

  // Text
  static const Color textPrimary = Color(0xFF2B2620);
  static const Color textSecondary = Color(0xFF5C554C);
  static const Color textInverse = Color(0xFFFAF6EF);

  // Primary / accent
  static const Color primary500 = Color(0xFF456F7A);
  static const Color primary600 = Color(0xFF3E6A76);
  static const Color primary100 = Color(0xFFDCEAEC);
  static const Color accent500 = Color(0xFF8C5A1F);
  static const Color accent100 = Color(0xFFF5E7CE);

  // Support / status
  static const Color supportSage = Color(0xFF819B78);
  static const Color supportLavender = Color(0xFFA79BB5);
  static const Color success500 = Color(0xFF4C704C);
  static const Color warning500 = Color(0xFF9E5941);
  static const Color danger500 = Color(0xFFA54E3D);

  /// One stable colour per game, reused on home, picker and in-game chrome.
  static const Color gameMemory = primary500;
  static const Color gameMissing = accent500;
  static const Color gameSorting = supportSage;
  static const Color gameWho = supportLavender;

  /// Outlines exist only for focus rings and the occasional divider.
  static const Color focusRing = primary500;
  static const Color outlineVariant = Color(0xFFD9CFC0);
  static const Color onSurfaceMuted = textSecondary;

  /// Chart series stay distinguishable without relying on colour alone.
  static const List<Color> chartSeries = <Color>[
    primary500,
    accent500,
    supportSage,
    supportLavender,
    textPrimary,
  ];

  // ---- Legacy aliases -----------------------------------------------------
  // Existing widgets still reference the Phase 1 names. Keeping aliases lets
  // the design system roll out without a risky 219-site rename.

  static const Color brightIvory = bgBase;
  static const Color white = bgRaised;
  static const Color deepBerry = textPrimary;
  static const Color royalPlum = primary500;
  static const Color blushRose = primary100;
  static const Color brightLavender = supportLavender;
  static const Color sunshineChampagne = accent100;
  static const Color coralPeach = Color(0xFFEBAF9E);
  static const Color berryRed = danger500;
  static const Color surfaceLow = bgSunken;
  static const Color surfaceHigh = accent100;
  static const Color surfaceHighest = Color(0xFFEFE4D3);
  static const Color outline = textSecondary;
}
