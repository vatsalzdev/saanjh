import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:material_ui/material_ui.dart';

/// One source of truth for the game order and its Daybreak colour + icon.
abstract final class GameCatalog {
  static const Map<GameType, Color> colors = <GameType, Color>{
    GameType.memoryRecall: AppColors.gameMemory,
    GameType.whatsMissing: AppColors.gameMissing,
    GameType.whereDoesItBelong: AppColors.gameSorting,
    GameType.whoIsThis: AppColors.gameWho,
    GameType.oddOneOut: AppColors.gameOddOneOut,
  };

  static const Map<GameType, IconData> icons = <GameType, IconData>{
    GameType.memoryRecall: Icons.auto_stories_rounded,
    GameType.whatsMissing: Icons.visibility_rounded,
    GameType.whereDoesItBelong: Icons.category_rounded,
    GameType.whoIsThis: Icons.people_alt_rounded,
    GameType.oddOneOut: Icons.grid_view_rounded,
  };

  static const List<GameType> types = <GameType>[
    GameType.memoryRecall,
    GameType.whoIsThis,
    GameType.whatsMissing,
    GameType.whereDoesItBelong,
    GameType.oddOneOut,
  ];
}
