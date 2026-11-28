import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Daybreak ladder: Baloo 2 for headings, buttons and numbers; Lexend for body.
/// Both families are bundled under assets/fonts, so no font is fetched.
abstract final class AppTypography {
  static const double heroSize = 48;
  static const double displaySize = 40;
  static const double headingSize = 32;
  static const double titleSize = 26;
  static const double bodySize = 20;
  static const double bodyLargeSize = 24;
  static const double labelSize = 20;
  static const double buttonSize = 24;
  static const double captionSize = 20;

  static final TextStyle hero = GoogleFonts.baloo2(
    fontSize: heroSize,
    height: 52 / 48,
    fontWeight: FontWeight.w700,
  );
  static final TextStyle display = GoogleFonts.baloo2(
    fontSize: displaySize,
    height: 46 / 40,
    fontWeight: FontWeight.w700,
  );
  static final TextStyle heading = GoogleFonts.baloo2(
    fontSize: headingSize,
    height: 38 / 32,
    fontWeight: FontWeight.w600,
  );

  /// Kept for older call sites; same value as [heading].
  static TextStyle get h3 => heading;

  static final TextStyle title = GoogleFonts.baloo2(
    fontSize: titleSize,
    height: 30 / 26,
    fontWeight: FontWeight.w700,
  );
  static final TextStyle body = GoogleFonts.lexend(
    fontSize: bodySize,
    height: 32 / 20,
    fontWeight: FontWeight.w500,
  );
  static final TextStyle bodyLarge = GoogleFonts.lexend(
    fontSize: bodyLargeSize,
    height: 36 / 24,
    fontWeight: FontWeight.w500,
  );
  static final TextStyle label = GoogleFonts.lexend(
    fontSize: labelSize,
    height: 26 / 20,
    fontWeight: FontWeight.w500,
  );
  static final TextStyle button = GoogleFonts.baloo2(
    fontSize: buttonSize,
    height: 28 / 24,
    fontWeight: FontWeight.w700,
  );
  static final TextStyle caption = GoogleFonts.lexend(
    fontSize: captionSize,
    height: 26 / 20,
    fontWeight: FontWeight.w500,
  );

  /// Legacy family names now resolve to the bundled Daybreak faces.
  static String get headlineFamily => hero.fontFamily!;
  static String get bodyFamily => body.fontFamily!;
  static String get fredoka => headlineFamily;
  static String get nunito => bodyFamily;
  static String get notoSans => bodyFamily;

  static String typographyFor(Locale locale) => bodyFamily;

  static TextTheme textThemeFor(Locale locale) {
    TextStyle headline(TextStyle style) => style.copyWith(color: AppColors.ink);
    TextStyle copy(TextStyle style) => style.copyWith(color: AppColors.ink);
    return TextTheme(
      displayLarge: headline(hero),
      displayMedium: headline(display),
      displaySmall: headline(heading),
      headlineLarge: headline(display),
      headlineMedium: headline(heading),
      headlineSmall: headline(title),
      titleLarge: headline(title),
      titleMedium: copy(body),
      titleSmall: copy(bodyLarge),
      bodyLarge: copy(bodyLarge),
      bodyMedium: copy(body),
      bodySmall: copy(label),
      labelLarge: copy(button),
      labelMedium: copy(label),
      labelSmall: copy(caption),
    );
  }
}
