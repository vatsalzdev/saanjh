import 'dart:math' as math;

import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.1 relative luminance.
double luminance(Color color) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrast(Color foreground, Color background) {
  final double a = luminance(foreground);
  final double b = luminance(background);
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void main() {
  const Map<String, List<Color>> bodyPairs = <String, List<Color>>{
    'ink on bg': <Color>[AppColors.ink, AppColors.bg],
    'ink on surface': <Color>[AppColors.ink, AppColors.surface],
    'ink on sunk': <Color>[AppColors.ink, AppColors.sunk],
    'ink on secondary': <Color>[AppColors.ink, AppColors.secondary],
    'ink on memory': <Color>[AppColors.ink, AppColors.gameMemory],
    'ink on missing': <Color>[AppColors.ink, AppColors.gameMissing],
    'ink on sorting': <Color>[AppColors.ink, AppColors.gameSorting],
    'ink on who': <Color>[AppColors.ink, AppColors.gameWho],
    'ink on odd one out': <Color>[AppColors.ink, AppColors.gameOddOneOut],
    'ink-2 on bg': <Color>[AppColors.ink2, AppColors.bg],
    'ink-2 on surface': <Color>[AppColors.ink2, AppColors.surface],
  };

  const Map<String, List<Color>> largeLabelPairs = <String, List<Color>>{
    'on-primary on primary': <Color>[AppColors.onPrimary, AppColors.primary],
    'on-primary on danger': <Color>[AppColors.onPrimary, AppColors.danger],
    'ink on secondary': <Color>[AppColors.ink, AppColors.secondary],
    'ink on success': <Color>[AppColors.ink, AppColors.success],
    'ink on warning': <Color>[AppColors.ink, AppColors.warning],
  };

  test('every body text pair meets WCAG AA 4.5:1', () {
    bodyPairs.forEach((String name, List<Color> pair) {
      expect(
        contrast(pair.first, pair.last),
        greaterThanOrEqualTo(4.5),
        reason:
            '$name is ${contrast(pair.first, pair.last).toStringAsFixed(2)}:1',
      );
    });
  });

  test('large button labels meet WCAG AA 3:1', () {
    largeLabelPairs.forEach((String name, List<Color> pair) {
      expect(
        contrast(pair.first, pair.last),
        greaterThanOrEqualTo(3),
        reason:
            '$name is ${contrast(pair.first, pair.last).toStringAsFixed(2)}:1',
      );
    });
  });

  test('ink is the exact Daybreak token, not pure black', () {
    expect(AppColors.ink, const Color(0xFF1E2B3C));
    expect(AppColors.ink, isNot(const Color(0xFF000000)));
  });

  test('games and moods keep their own tokens', () {
    expect(
      <Color>{
        AppColors.gameMemory,
        AppColors.gameMissing,
        AppColors.gameSorting,
        AppColors.gameWho,
        AppColors.gameOddOneOut,
      }.length,
      5,
    );
    expect(AppColors.moodHappy, AppColors.success);
    expect(AppColors.moodOkay, AppColors.warning);
    expect(AppColors.moodSad, AppColors.gameMemory);
  });
}
