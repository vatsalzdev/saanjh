import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The home header: a mist card with a simple sun-and-hills scene that moves
/// with the time of day. All shapes use Daybreak tokens; no image is required.
class SkyCard extends StatelessWidget {
  const SkyCard({required this.heading, required this.date, super.key});

  final String heading;
  final String date;

  @override
  Widget build(BuildContext context) {
    final int hour = DateTime.now().hour;
    return Semantics(
      header: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 220),
          padding: const EdgeInsets.fromLTRB(
            AppMetrics.space3,
            AppMetrics.space5,
            AppMetrics.space3,
            AppMetrics.space3,
          ),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
            boxShadow: AppMetrics.blockShadow(AppColors.line),
          ),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(painter: _SkyPainter(hour: hour)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    heading,
                    style: AppTypography.hero.copyWith(color: AppColors.ink),
                  ),
                  const SizedBox(height: AppMetrics.space1),
                  Text(
                    date,
                    style: AppTypography.body.copyWith(color: AppColors.ink2),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({required this.hour});

  final int hour;

  @override
  void paint(Canvas canvas, Size size) {
    final bool morning = hour < 12;
    final bool evening = hour >= 17;
    final Offset sun = Offset(
      morning
          ? size.width * 0.18
          : evening
          ? size.width * 0.80
          : size.width * 0.5,
      evening ? size.height * 0.72 : size.height * 0.32,
    );
    canvas.drawCircle(
      sun,
      32,
      Paint()
        ..color = morning
            ? AppColors.warning
            : evening
            ? AppColors.gameWho
            : AppColors.secondary,
    );

    final Path backHill = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.52,
        size.width * 0.62,
        size.height * 0.84,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 1.02,
        size.width,
        size.height * 0.76,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backHill, Paint()..color = AppColors.gameMemory);

    final Path frontHill = Path()
      ..moveTo(0, size.height * 0.94)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.70,
        size.width * 0.58,
        size.height * 0.96,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 1.08,
        size.width,
        size.height * 0.88,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontHill, Paint()..color = AppColors.success);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.hour != hour;
}
