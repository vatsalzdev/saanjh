import 'package:material_ui/material_ui.dart';

/// The Brighter Vintage Rose & Lavender palette.
///
/// Every value here is fixed by the design brief. Pastels are surfaces and
/// accents only; they are never used for body text. The berry red is reserved
/// for caregiver and doctor screens and must always be paired with an icon and
/// text, never used as the only signal.
abstract final class AppColors {
  static const Color brightIvory = Color(0xFFFFF5E9);
  static const Color blushRose = Color(0xFFF0C2C8);
  static const Color brightLavender = Color(0xFFCDBCEB);
  static const Color royalPlum = Color(0xFF805080);
  static const Color sunshineChampagne = Color(0xFFF3D18D);
  static const Color deepBerry = Color(0xFF55404C);
  static const Color coralPeach = Color(0xFFEBAF9E);

  /// Derived from the palette for caregiver/doctor error and warning states.
  /// Contrast on ivory is 7.09:1.
  static const Color berryRed = Color(0xFF8F3446);

  /// Quiet surface tints built from the palette, used for cards and dividers.
  static const Color surfaceLow = Color(0xFFFFF9F2);
  static const Color surfaceHigh = Color(0xFFF7E7DB);
  static const Color surfaceHighest = Color(0xFFF1DDD0);
  static const Color outline = Color(0xFF8A6B78);
  static const Color outlineVariant = Color(0xFFDCC7CE);
  static const Color onSurfaceMuted = Color(0xFF6B5560);

  /// Chart series are always paired with distinct markers or line styles.
  static const List<Color> chartSeries = <Color>[
    royalPlum,
    coralPeach,
    sunshineChampagne,
    brightLavender,
    deepBerry,
  ];

  static const Color white = Color(0xFFFFFFFF);
}
