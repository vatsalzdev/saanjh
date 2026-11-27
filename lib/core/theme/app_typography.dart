import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Typography for the app.
///
/// Noto Sans is bundled as an asset so the app never downloads a font at
/// runtime. When another script is added, add its font family to pubspec.yaml
/// and return it from [typographyFor] for that locale. For example:
///
/// ```dart
/// if (locale.languageCode == 'hi') return 'NotoSansDevanagari';
/// ```
abstract final class AppTypography {
  static const String notoSans = 'NotoSans';

  /// The family used for [locale].
  ///
  /// Only Noto Sans is bundled today. This function is the single place to
  /// plug in Noto Sans Devanagari or another script-specific family later.
  static String typographyFor(Locale locale) {
    return notoSans;
  }

  static TextTheme textThemeFor(Locale locale) {
    final String family = typographyFor(locale);
    final TextTheme base = TextTheme(
      displayLarge: TextStyle(
        fontFamily: family,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        fontFamily: family,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      displaySmall: TextStyle(
        fontFamily: family,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      headlineLarge: TextStyle(
        fontFamily: family,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontFamily: family,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      headlineSmall: TextStyle(
        fontFamily: family,
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontFamily: family,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontFamily: family,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: family,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      labelLarge: TextStyle(
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      labelMedium: TextStyle(
        fontFamily: family,
        fontSize: 18,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      labelSmall: TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
    );

    return base.apply(
      fontFamily: family,
      bodyColor: AppColors.deepBerry,
      displayColor: AppColors.deepBerry,
    );
  }
}
