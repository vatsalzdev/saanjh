import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The app theme, built by hand from the fixed palette.
///
/// We deliberately do not use `ColorScheme.fromSeed`: the brief specifies
/// exact colours, and a generated scheme would drift away from them.
abstract final class AppTheme {
  static ThemeData light({Locale locale = const Locale('en')}) {
    final ColorScheme scheme = const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.royalPlum,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.blushRose,
      onPrimaryContainer: AppColors.deepBerry,
      secondary: AppColors.brightLavender,
      onSecondary: AppColors.deepBerry,
      secondaryContainer: AppColors.brightLavender,
      onSecondaryContainer: AppColors.deepBerry,
      tertiary: AppColors.sunshineChampagne,
      onTertiary: AppColors.deepBerry,
      tertiaryContainer: AppColors.sunshineChampagne,
      onTertiaryContainer: AppColors.deepBerry,
      error: AppColors.berryRed,
      onError: AppColors.white,
      errorContainer: Color(0xFFF6DDE1),
      onErrorContainer: AppColors.deepBerry,
      surface: AppColors.brightIvory,
      onSurface: AppColors.deepBerry,
      surfaceDim: Color(0xFFEAD9CB),
      surfaceBright: AppColors.white,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: Color(0xFFFBEEE2),
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
      onSurfaceVariant: AppColors.onSurfaceMuted,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      shadow: AppColors.deepBerry,
      scrim: AppColors.deepBerry,
      inverseSurface: AppColors.deepBerry,
      onInverseSurface: AppColors.brightIvory,
      inversePrimary: AppColors.blushRose,
      surfaceTint: Colors.transparent,
    );

    final TextTheme textTheme = AppTypography.textThemeFor(locale);
    final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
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
        titleTextStyle: textTheme.titleLarge,
        iconTheme: const IconThemeData(size: 28, color: AppColors.deepBerry),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 56)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.blushRose;
            }
            return AppColors.royalPlum;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.deepBerry;
            }
            return AppColors.white;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(64, 56)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.deepBerry,
          ),
          side: const WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: AppColors.outline, width: 2),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(buttonShape),
          textStyle: WidgetStatePropertyAll<TextStyle?>(
            textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.royalPlum,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          iconSize: const WidgetStatePropertyAll<double>(26),
          foregroundColor: const WidgetStatePropertyAll<Color>(
            AppColors.deepBerry,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.royalPlum, width: 2),
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceMuted,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.brightLavender,
        selectedColor: AppColors.royalPlum,
        labelStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.deepBerry,
        ),
        secondaryLabelStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.white,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.brightIvory,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepBerry,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.brightIvory,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.royalPlum,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
