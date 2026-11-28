import 'package:material_ui/material_ui.dart';

/// Daybreak palette. Every value comes from design.md; no pure white or black.
abstract final class AppColors {
  // Surfaces and ink
  static const Color bg = Color(0xFFE8EEF0);
  static const Color surface = Color(0xFFF7F5EE);
  static const Color sunk = Color(0xFFD9E2E6);
  static const Color line = Color(0xFFBFCCD3);
  static const Color ink = Color(0xFF1E2B3C);
  static const Color ink2 = Color(0xFF46566A);

  // Actions
  static const Color primary = Color(0xFF2F55A4);
  static const Color primaryEdge = Color(0xFF1E3A75);
  static const Color onPrimary = Color(0xFFF7F5EE);
  static const Color secondary = Color(0xFFF3D98B);
  static const Color secondaryEdge = Color(0xFFCDB05A);

  // Meaning
  static const Color success = Color(0xFF5E9E75);
  static const Color successEdge = Color(0xFF3F7655);
  static const Color warning = Color(0xFFE8B84A);
  static const Color danger = Color(0xFFA85A4A);
  static const Color dangerEdge = Color(0xFF7B3E31);

  /// Ambient part of the block shadow: rgba(30,43,60,.14) / .12.
  static const Color ambientShadow = Color(0x241E2B3C);
  static const Color ambientShadowPressed = Color(0x1F1E2B3C);

  // One stable colour per game, with its hard edge.
  static const Color gameMemory = Color(0xFF9CAAE3);
  static const Color gameMemoryEdge = Color(0xFF6D7CC0);
  static const Color gameMissing = Color(0xFFF2D27A);
  static const Color gameMissingEdge = Color(0xFFCBA640);
  static const Color gameSorting = Color(0xFF8FCDB2);
  static const Color gameSortingEdge = Color(0xFF5FA383);
  static const Color gameWho = Color(0xFFF2AB92);
  static const Color gameWhoEdge = Color(0xFFC97E63);
  static const Color gameOddOneOut = Color(0xFFC9A9DE);
  static const Color gameOddOneOutEdge = Color(0xFF9C7BB5);

  static const Color moodHappy = success;
  static const Color moodOkay = warning;
  static const Color moodSad = gameMemory;

  /// The hard bottom edge paired with each game colour.
  static Color gameEdge(Color color) {
    if (color == gameMemory) return gameMemoryEdge;
    if (color == gameMissing) return gameMissingEdge;
    if (color == gameSorting) return gameSortingEdge;
    if (color == gameWho) return gameWhoEdge;
    if (color == gameOddOneOut) return gameOddOneOutEdge;
    return line;
  }

  static const List<Color> chartSeries = <Color>[
    gameMemory,
    secondary,
    gameOddOneOut,
    gameSorting,
    warning,
  ];

  // ---- Old names, new Daybreak values -------------------------------------
  // Kept so call sites migrate one screen at a time without colour drift.

  static const Color bgBase = bg;
  static const Color bgRaised = surface;
  static const Color bgSunken = sunk;
  static const Color surfaceHighlight = secondary;
  static const Color textPrimary = ink;
  static const Color textSecondary = ink2;
  static const Color textInverse = onPrimary;
  static const Color primary500 = primary;
  static const Color primary600 = primaryEdge;
  static const Color primary100 = sunk;
  static const Color accent500 = primary;
  static const Color accent100 = sunk;
  static const Color tertiary500 = secondary;
  static const Color supportSage = success;
  static const Color successSoft = sunk;
  static const Color successDeep = successEdge;
  static const Color supportLavender = gameOddOneOut;
  static const Color success500 = success;
  static const Color warning500 = warning;
  static const Color danger500 = danger;
  static const Color info500 = primary;
  static const Color focusRing = warning;
  static const Color outlineVariant = line;
  static const Color onSurfaceMuted = ink2;
  static const Color playfulShadow = line;

  static const Color brightIvory = bg;
  static const Color white = surface;
  static const Color deepBerry = ink;
  static const Color royalPlum = primary;
  static const Color blushRose = sunk;
  static const Color brightLavender = gameOddOneOut;
  static const Color sunshineChampagne = secondary;
  static const Color coralPeach = gameWho;
  static const Color berryRed = danger;
  static const Color surfaceLow = sunk;
  static const Color surfaceHigh = secondary;
  static const Color surfaceHighest = line;
  static const Color outline = ink2;
}
