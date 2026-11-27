import 'package:material_ui/material_ui.dart';

/// Gentle, predictable motion tokens.
///
/// Nothing flashes, strobes, parallaxes, changes direction suddenly or loops
/// forever. Every duration collapses to zero under [MotionScope] when the
/// platform requests reduced motion.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration base = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 560);
  static const Duration celebrate = Duration(milliseconds: 900);
  static const Duration staggerStep = Duration(milliseconds: 80);
  static const Duration imageIn = Duration(milliseconds: 280);

  static const Curve entrance = Curves.easeOutCubic;
  static const Curve transition = Curves.easeInOutCubic;

  /// Duration for [context], already reduced when required.
  static Duration of(BuildContext context, Duration duration) =>
      MotionScope.durationOf(context, duration);

  /// Curve for [context]; reduced motion still uses a curve but zero duration.
  static Curve curveOf(BuildContext context, Curve curve) =>
      MotionScope.reducedOf(context) ? Curves.linear : curve;
}

/// Provides reduced-motion state from `MediaQuery.disableAnimations` to the
/// whole tree. Place once above the router.
class MotionScope extends StatelessWidget {
  const MotionScope({required this.child, super.key});

  final Widget child;

  static bool reducedOf(BuildContext context) {
    final _MotionScopeData? data =
        context.dependOnInheritedWidgetOfExactType<_MotionScopeData>();
    return data?.reduced ?? false;
  }

  static Duration durationOf(BuildContext context, Duration duration) =>
      reducedOf(context) ? Duration.zero : duration;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return _MotionScopeData(reduced: reduced, child: child);
  }
}

class _MotionScopeData extends InheritedWidget {
  const _MotionScopeData({required this.reduced, required super.child});

  final bool reduced;

  @override
  bool updateShouldNotify(_MotionScopeData oldWidget) =>
      oldWidget.reduced != reduced;
}
