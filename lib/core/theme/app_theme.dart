import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Dementia-appropriate theme: warm low-arousal surfaces, large targets and
/// no hard borders except focus rings. Built by hand so tokens cannot drift.
abstract final class AppTheme {
  static ThemeData light({Locale locale = const Locale('en')}) {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary500,
      onPrimary: AppColors.textInverse,
      primaryContainer: AppColors.primary100,
      onPrimaryContainer: AppColors.textPrimary,
      secondary: AppColors.accent500,
      onSecondary: AppColors.textInverse,
      secondaryContainer: AppColors.accent100,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppColors.supportSage,
      onTertiary: AppColors.textPrimary,
      tertiaryContainer: AppColors.accent100,
      onTertiaryContainer: AppColors.textPrimary,
      error: AppColors.danger500,
      onError: AppColors.textInverse,
      errorContainer: AppColors.accent100,
      onErrorContainer: AppColors.textPrimary,
      surface: AppColors.bgBase,
      onSurface: AppColors.textPrimary,
      surfaceDim: AppColors.bgSunken,
      surfaceBright: AppColors.bgRaised,
      surfaceContainerLowest: AppColors.bgRaised,
      surfaceContainerLow: AppColors.bgBase,
      surfaceContainer: AppColors.bgSunken,
      surfaceContainerHigh: AppColors.accent100,
      surfaceContainerHighest: AppColors.primary100,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.focusRing,
      outlineVariant: AppColors.outlineVariant,
      shadow: AppColors.textPrimary,
      scrim: AppColors.textPrimary,
      inverseSurface: AppColors.textPrimary,
      onInverseSurface: AppColors.textInverse,
      inversePrimary: AppColors.primary100,
      surfaceTint: Colors.transparent,
    );

    final TextTheme textTheme = AppTypography.textThemeFor(locale);
    final String family = AppTypography.typographyFor(locale);
    const RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(AppMetrics.buttonRadius),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: AppTypography.typographyFor(locale),
      textTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.heading.copyWith(fontFamily: family),
        iconTheme: const IconThemeData(size: 32, color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetrics.largeCardRadius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size(AppMetrics.primaryTarget, AppMetrics.primaryTarget),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
              horizontal: AppMetrics.space4,
              vertical: AppMetrics.space2,
            ),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            AppTypography.button.copyWith(fontFamily: family),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.bgSunken;
            }
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primary600;
            }
            return AppColors.primary500;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.textSecondary;
            }
            return AppColors.textInverse;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size(AppMetrics.secondaryTarget, AppMetrics.secondaryTarget),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
              horizontal: AppMetrics.s6,
              vertical: AppMetrics.s3,
            ),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            AppTypography.button.copyWith(fontFamily: family),
          ),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.textPrimary,
          ),
          side: const WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: AppColors.focusRing, width: AppMetrics.focusRingWidth),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size(AppMetrics.secondaryTarget, AppMetrics.secondaryTarget),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            AppTypography.label.copyWith(fontFamily: family),
          ),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.primary500,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size(AppMetrics.secondaryTarget, AppMetrics.secondaryTarget),
          ),
          iconSize: const WidgetStatePropertyAll<double>(32),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.textPrimary,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.bgRaised,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppMetrics.s4,
          vertical: AppMetrics.s3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.inputRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.inputRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.inputRadius),
          borderSide: const BorderSide(
            color: AppColors.focusRing,
            width: AppMetrics.focusRingWidth,
          ),
        ),
        labelStyle: AppTypography.label,
        hintStyle: AppTypography.label.copyWith(color: AppColors.textSecondary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primary100,
        selectedColor: AppColors.primary500,
        labelStyle: AppTypography.label.copyWith(color: AppColors.textPrimary),
        secondaryLabelStyle: AppTypography.label.copyWith(
          color: AppColors.textInverse,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppMetrics.s4,
          vertical: AppMetrics.s2,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTypography.heading.copyWith(fontFamily: family),
        contentTextStyle: AppTypography.body.copyWith(fontFamily: family),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetrics.largeCardRadius),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bgBase,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppMetrics.largeCardRadius),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: AppTypography.label.copyWith(
          fontFamily: family,
          color: AppColors.textInverse,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetrics.smallRadius),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary500,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
