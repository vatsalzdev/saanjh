import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:material_ui/material_ui.dart';

/// A quiet silhouette for a personal picture whose file is missing or corrupt.
class MemoryPhotoPlaceholder extends StatelessWidget {
  const MemoryPhotoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        alignment: Alignment.center,
        color: AppColors.bgSunken,
        child: Icon(
          Icons.person_outline_rounded,
          size: AppMetrics.s12,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Error builder for custom Memory Lane pictures.
Widget memoryPhotoFallback(
  BuildContext context,
  Object error,
  StackTrace? stackTrace,
) => const MemoryPhotoPlaceholder();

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
