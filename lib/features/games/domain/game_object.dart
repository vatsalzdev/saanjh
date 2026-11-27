import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/object_category.dart';

/// A familiar object used by the shared game dataset.
///
/// [nameKey] is a localization key, never English text. [assetPath] is resolved
/// through the bundled asset catalog. [categoryId] is a single, unambiguous
/// category for sorting games.
class GameObject {
  const GameObject({
    required this.id,
    required this.nameKey,
    required this.assetPath,
    required this.categoryId,
    required this.tags,
    required this.tier,
  });

  final String id;
  final String nameKey;
  final String assetPath;
  final ObjectCategory categoryId;
  final Set<String> tags;
  final Difficulty tier;
}
