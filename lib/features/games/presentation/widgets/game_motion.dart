import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// One gentle fade-and-slide when a game card first appears.
/// Never flashes; duration collapses to zero under reduced motion.
class GameEntrance extends StatelessWidget {
  const GameEntrance({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Duration duration = AppMotion.of(context, AppMotion.base);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: AppMotion.curveOf(context, AppMotion.entrance),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Fades one board item in after a short, index-based delay so a row of
/// choices arrives in reading order instead of all at once.
class GameStagger extends StatelessWidget {
  const GameStagger({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  static final Tween<double> _tween = Tween<double>(begin: 0, end: 1);

  @override
  Widget build(BuildContext context) {
    final Duration duration = AppMotion.of(context, AppMotion.base);
    final Duration delay = AppMotion.of(context, AppMotion.staggerStep) * index;
    final int totalMs = (duration + delay).inMilliseconds;
    final double start = totalMs == 0 ? 0 : delay.inMilliseconds / totalMs;
    return TweenAnimationBuilder<double>(
      tween: _tween,
      duration: duration + delay,
      curve: Interval(
        start,
        1,
        curve: AppMotion.curveOf(context, AppMotion.entrance),
      ),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// A single soft radial-feeling glow on round completion. No loops, no bursts.
class GameRoundGlow extends StatelessWidget {
  const GameRoundGlow({
    required this.active,
    required this.color,
    required this.child,
    super.key,
  });

  final bool active;
  final Color color;
  final Widget child;

  static final Tween<double> _tween = Tween<double>(begin: 0, end: 1);

  static double _glowAlpha(double value) =>
      value < 0.4 ? 0.10 * (value / 0.4) : 0.10 * (1 - (value - 0.4) / 0.6);

  @override
  Widget build(BuildContext context) {
    if (!active) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: _tween,
      duration: AppMotion.of(context, AppMotion.celebrate),
      curve: AppMotion.curveOf(context, AppMotion.entrance),
      builder: (BuildContext context, double value, Widget? child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: _glowAlpha(value)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: child,
        );
      },
      child: child,
    );
  }
}
