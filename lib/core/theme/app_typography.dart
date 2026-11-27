import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Large, readable type scale for dementia care.
///
/// Body text is never smaller than 20sp. Caption (16sp) is reserved for
/// non-essential chrome such as version strings. Noto Sans is bundled locally.
abstract final class AppTypography {
  static const String notoSans = 'NotoSans';

  static const double displaySize = 36;
  static const double headingSize = 28;
  static const double titleSize = 24;
  static const double bodySize = 20;
  static const double labelSize = 18;
  static const double buttonSize = 20;
  static const double captionSize = 16;

  static const TextStyle display = TextStyle(
    fontSize: displaySize,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle heading = TextStyle(
    fontSize: headingSize,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle title = TextStyle(
    fontSize: titleSize,
    height: 1.3,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle body = TextStyle(
    fontSize: bodySize,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle label = TextStyle(
    fontSize: labelSize,
    height: 1.4,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle button = TextStyle(
    fontSize: buttonSize,
    height: 1.0,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle caption = TextStyle(
    fontSize: captionSize,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );

  /// Only Noto Sans is bundled. This is the single place to plug in another
  /// script-specific family later (e.g. Noto Sans Devanagari for Hindi).
  static String typographyFor(Locale locale) => notoSans;

  static TextTheme textThemeFor(Locale locale) {
    final String family = typographyFor(locale);
    TextStyle styled(TextStyle style) => style.copyWith(
          fontFamily: family,
          color: AppColors.textPrimary,
        );
    return TextTheme(
      displayLarge: styled(display),
      displayMedium: styled(heading),
      displaySmall: styled(title),
      headlineLarge: styled(heading),
      headlineMedium: styled(title),
      headlineSmall: styled(title),
      titleLarge: styled(title),
      titleMedium: styled(body),
      titleSmall: styled(body),
      bodyLarge: styled(body),
      bodyMedium: styled(body),
      bodySmall: styled(caption),
      labelLarge: styled(button),
      labelMedium: styled(label),
      labelSmall: styled(caption),
    );
  }
}
