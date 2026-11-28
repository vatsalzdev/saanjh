import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps a missing bundled image from crashing a game or the gallery.
Widget imageLoadFallback(
  BuildContext context,
  Object error,
  StackTrace? stackTrace,
) {
  return ExcludeSemantics(
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.bgSunken,
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
      ),
      child: Icon(
        Icons.image_not_supported_outlined,
        size: AppMetrics.s12,
        color: AppColors.textSecondary,
      ),
    ),
  );
}
