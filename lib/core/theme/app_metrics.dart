import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Daybreak spacing, shape and block-shadow tokens.
abstract final class AppMetrics {
  // 8 / 16 / 24 / 32 / 48 spacing ladder.
  static const double space1 = 8;
  static const double space2 = 16;
  static const double space3 = 24;
  static const double space4 = 32;
  static const double space5 = 48;

  // Legacy names kept for call-site compatibility.
  static const double s1 = space1;
  static const double s2 = space1;
  static const double s3 = space2;
  static const double s4 = space2;
  static const double s5 = space5;
  static const double s6 = space3;
  static const double s8 = space4;
  static const double s12 = space5;

  static const double minTouchTarget = 48;
  static const double primaryTarget = 64;
  static const double secondaryTarget = 64;
  static const double focusRingWidth = 4;

  static const double cardRadius = 28;
  static const double buttonRadius = 26;
  static const double chipRadius = 20;
  static const double smallRadius = chipRadius;
  static const double inputRadius = chipRadius;
  static const double largeCardRadius = cardRadius;
  static const double pillRadius = 9999;

  static const double blockEdgeOffset = 6;
  static const double pressedEdgeOffset = 2;
  static const double pressTranslateY = 4;
  static const Duration pressDuration = Duration(milliseconds: 120);

  static const BoxShadow playfulShadow = BoxShadow(
    color: AppColors.line,
    offset: Offset(0, blockEdgeOffset),
  );
  static const BoxShadow softElevation = BoxShadow(
    color: AppColors.ambientShadow,
    offset: Offset(0, 14),
    blurRadius: 22,
  );

  /// Hard coloured edge plus soft ambient depth, exactly as in design.md.
  static List<BoxShadow> blockShadow(Color edge) => <BoxShadow>[
        BoxShadow(
          color: edge,
          offset: const Offset(0, blockEdgeOffset),
        ),
        const BoxShadow(
          color: AppColors.ambientShadow,
          offset: Offset(0, 14),
          blurRadius: 22,
        ),
      ];

  /// The pressed block shadow: 4px down, short edge, tight ambient depth.
  static List<BoxShadow> pressedShadow(Color edge) => <BoxShadow>[
        BoxShadow(
          color: edge,
          offset: const Offset(0, pressedEdgeOffset),
        ),
        const BoxShadow(
          color: AppColors.ambientShadowPressed,
          offset: Offset(0, 4),
          blurRadius: 8,
        ),
      ];

  static const EdgeInsets cardPadding = EdgeInsets.all(space3);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: space3,
    vertical: space1,
  );
}
