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

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.celebrate),
      curve: AppMotion.curveOf(context, AppMotion.entrance),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
