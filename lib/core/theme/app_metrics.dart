import 'package:material_ui/material_ui.dart';

/// Spacing, shape and elevation tokens.
///
/// Large targets and generous rhythm matter more here than visual density.
abstract final class AppMetrics {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s12 = 48;

  static const double primaryTarget = 88;
  static const double secondaryTarget = 64;
  static const double focusRingWidth = 3;

  static const double cardRadius = 20;
  static const double pillRadius = 28;
  static const double inputRadius = 16;

  static const BoxShadow softElevation = BoxShadow(
    color: Color(0x0F000000), // black at 6% opacity
    offset: Offset(0, 4),
    blurRadius: 16,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(s6);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: s6,
    vertical: s4,
  );
}
