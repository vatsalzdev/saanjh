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
  const Map<String, List<Color>> textPairs = <String, List<Color>>{
    'text.primary on bg.base': <Color>[
      AppColors.textPrimary,
      AppColors.bgBase,
    ],
    'text.primary on bg.raised': <Color>[
      AppColors.textPrimary,
      AppColors.bgRaised,
    ],
    'text.primary on bg.sunken': <Color>[
      AppColors.textPrimary,
      AppColors.bgSunken,
    ],
    'text.primary on primary.100': <Color>[
      AppColors.textPrimary,
      AppColors.primary100,
    ],
    'text.primary on accent.100': <Color>[
      AppColors.textPrimary,
      AppColors.accent100,
    ],
    'text.primary on support.sage': <Color>[
      AppColors.textPrimary,
      AppColors.supportSage,
    ],
    'text.primary on support.lavender': <Color>[
      AppColors.textPrimary,
      AppColors.supportLavender,
    ],
    'text.secondary on bg.base': <Color>[
      AppColors.textSecondary,
      AppColors.bgBase,
    ],
    'text.secondary on bg.raised': <Color>[
      AppColors.textSecondary,
      AppColors.bgRaised,
    ],
    'text.secondary on bg.sunken': <Color>[
      AppColors.textSecondary,
      AppColors.bgSunken,
    ],
    'text.inverse on primary.500': <Color>[
      AppColors.textInverse,
      AppColors.primary500,
    ],
    'text.inverse on primary.600': <Color>[
      AppColors.textInverse,
      AppColors.primary600,
    ],
    'text.inverse on accent.500': <Color>[
      AppColors.textInverse,
      AppColors.accent500,
    ],
    'text.inverse on success.500': <Color>[
      AppColors.textInverse,
      AppColors.success500,
    ],
    'text.inverse on warning.500': <Color>[
      AppColors.textInverse,
      AppColors.warning500,
    ],
    'text.inverse on danger.500': <Color>[
      AppColors.textInverse,
      AppColors.danger500,
    ],
    'text.inverse on text.primary': <Color>[
      AppColors.textInverse,
      AppColors.textPrimary,
    ],
  };

  test('every text pair meets WCAG AA 4.5:1', () {
    textPairs.forEach((String name, List<Color> pair) {
      expect(
        contrast(pair.first, pair.last),
        greaterThanOrEqualTo(4.5),
        reason: '$name is ${contrast(pair.first, pair.last).toStringAsFixed(2)}:1',
      );
    });
  });

  test('no pure black or pure white text token', () {
    expect(AppColors.textPrimary, isNot(const Color(0xFF000000)));
    expect(AppColors.textInverse, isNot(const Color(0xFFFFFFFF)));
  });

  test('game category colours are distinct tokens', () {
    expect(
      <Color>{
        AppColors.gameMemory,
        AppColors.gameMissing,
        AppColors.gameSorting,
        AppColors.gameWho,
      }.length,
      4,
    );
  });
}
