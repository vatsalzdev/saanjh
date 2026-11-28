import 'dart:math' as math;

import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_theme.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.1 relative luminance.
double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color foreground, Color background) {
  final double a = _luminance(foreground);
  final double b = _luminance(background);
  final double lighter = math.max(a, b);
  final double darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Daybreak palette', () {
    test('uses the exact design.md tokens', () {
      expect(AppColors.bg, const Color(0xFFE8EEF0));
      expect(AppColors.surface, const Color(0xFFF7F5EE));
      expect(AppColors.sunk, const Color(0xFFD9E2E6));
      expect(AppColors.line, const Color(0xFFBFCCD3));
      expect(AppColors.ink, const Color(0xFF1E2B3C));
      expect(AppColors.ink2, const Color(0xFF46566A));
      expect(AppColors.primary, const Color(0xFF2F55A4));
      expect(AppColors.primaryEdge, const Color(0xFF1E3A75));
      expect(AppColors.onPrimary, const Color(0xFFF7F5EE));
      expect(AppColors.secondary, const Color(0xFFF3D98B));
      expect(AppColors.secondaryEdge, const Color(0xFFCDB05A));
      expect(AppColors.success, const Color(0xFF5E9E75));
      expect(AppColors.successEdge, const Color(0xFF3F7655));
      expect(AppColors.warning, const Color(0xFFE8B84A));
      expect(AppColors.danger, const Color(0xFFA85A4A));
      expect(AppColors.dangerEdge, const Color(0xFF7B3E31));
    });

    test('games carry their own colour and hard edge', () {
      expect(AppColors.gameMemory, const Color(0xFF9CAAE3));
      expect(
        AppColors.gameEdge(AppColors.gameMemory),
        AppColors.gameMemoryEdge,
      );
      expect(AppColors.gameMissing, const Color(0xFFF2D27A));
      expect(
        AppColors.gameEdge(AppColors.gameMissing),
        AppColors.gameMissingEdge,
      );
      expect(AppColors.gameSorting, const Color(0xFF8FCDB2));
      expect(
        AppColors.gameEdge(AppColors.gameSorting),
        AppColors.gameSortingEdge,
      );
      expect(AppColors.gameWho, const Color(0xFFF2AB92));
      expect(AppColors.gameEdge(AppColors.gameWho), AppColors.gameWhoEdge);
      expect(AppColors.gameOddOneOut, const Color(0xFFC9A9DE));
      expect(
        AppColors.gameEdge(AppColors.gameOddOneOut),
        AppColors.gameOddOneOutEdge,
      );
    });

    test('ink stays readable on every light accent', () {
      for (final Color accent in <Color>[
        AppColors.surface,
        AppColors.sunk,
        AppColors.secondary,
        AppColors.gameMemory,
        AppColors.gameMissing,
        AppColors.gameSorting,
        AppColors.gameWho,
        AppColors.gameOddOneOut,
      ]) {
        expect(
          _contrast(AppColors.ink, accent),
          greaterThanOrEqualTo(4.5),
          reason: 'ink on $accent',
        );
      }
    });

    test('action labels stay readable', () {
      expect(
        _contrast(AppColors.onPrimary, AppColors.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.onPrimary, AppColors.danger),
        greaterThanOrEqualTo(3),
      );
      expect(
        _contrast(AppColors.ink, AppColors.secondary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('no token is pure white or pure black', () {
      for (final Color token in <Color>[
        AppColors.bg,
        AppColors.surface,
        AppColors.sunk,
        AppColors.line,
        AppColors.ink,
        AppColors.ink2,
        AppColors.primary,
        AppColors.secondary,
        AppColors.onPrimary,
      ]) {
        expect(token, isNot(const Color(0xFFFFFFFF)));
        expect(token, isNot(const Color(0xFF000000)));
      }
    });
  });

  group('theme', () {
    test('uses the manual Daybreak scheme', () {
      final ThemeData theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.surface, AppColors.bg);
      expect(theme.colorScheme.onSurface, AppColors.ink);
      expect(theme.scaffoldBackgroundColor, AppColors.bg);
      expect(theme.textTheme.bodyMedium?.fontFamily, AppTypography.bodyFamily);
    });

    test('buttons are 64px blocks with a 26px radius', () {
      final ThemeData theme = AppTheme.light();
      final Size? size = theme.filledButtonTheme.style?.minimumSize?.resolve(
        const <WidgetState>{},
      );
      expect(size?.height, 64);
      expect(
        theme.filledButtonTheme.style?.shape?.resolve(const <WidgetState>{}) ==
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(26)),
            ),
        isTrue,
      );
      expect(AppMetrics.cardRadius, 28);
      expect(AppMetrics.buttonRadius, 26);
      expect(AppMetrics.chipRadius, 20);
      expect(AppMetrics.pressDuration, const Duration(milliseconds: 120));
      expect(AppMetrics.pressTranslateY, 4);
    });

    test('block shadow is a hard edge plus soft ambient depth', () {
      final List<BoxShadow> rest = AppMetrics.blockShadow(
        AppColors.primaryEdge,
      );
      expect(rest.first.color, AppColors.primaryEdge);
      expect(rest.first.offset, const Offset(0, 6));
      expect(rest.first.blurRadius, 0);
      expect(rest.last.offset, const Offset(0, 14));
      expect(rest.last.blurRadius, 22);

      final List<BoxShadow> pressed = AppMetrics.pressedShadow(
        AppColors.primaryEdge,
      );
      expect(pressed.first.offset, const Offset(0, 2));
      expect(pressed.last.blurRadius, 8);
    });

    test('text theme matches the bundled Daybreak ladder', () {
      final TextTheme text = AppTypography.textThemeFor(const Locale('en'));
      expect(AppTypography.heroSize, 48);
      expect(AppTypography.displaySize, 40);
      expect(AppTypography.headingSize, 32);
      expect(AppTypography.bodySize, 20);
      expect(AppTypography.bodyLargeSize, 24);
      expect(AppTypography.buttonSize, 24);
      expect(AppTypography.hero.fontFamily, contains('Baloo2'));
      expect(AppTypography.body.fontFamily, contains('Lexend'));
      expect(text.displayLarge?.fontSize, 48);
      expect(text.displayLarge?.height, 52 / 48);
      expect(text.displayLarge?.fontWeight, FontWeight.w700);
      expect(text.headlineMedium?.fontWeight, FontWeight.w600);
      expect(text.bodyMedium?.fontSize, 20);
      expect(text.bodyMedium?.height, 32 / 20);
      expect(text.bodyMedium?.fontWeight, FontWeight.w500);
      expect(text.bodyLarge?.fontSize, 24);
      expect(text.labelLarge?.fontFamily, contains('Baloo2'));
      expect(text.labelLarge?.fontWeight, FontWeight.w700);
    });
  });
}
