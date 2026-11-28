import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/game_catalog.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The second stop on the floating nav: the same five games, one per row.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.navGames,
      navDestination: NavDestination.games,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final GameType type in GameCatalog.types) ...<Widget>[
            GameTile(
              key: Key('game-card-${type.id}'),
              title: gameTitle(context.l10n, type),
              description: gameDescription(context.l10n, type),
              icon: GameCatalog.icons[type]!,
              color: GameCatalog.colors[type]!,
              onTap: () => context.go('/patient/game/${type.id}'),
            ),
            const SizedBox(height: AppMetrics.space2),
          ],
        ],
      ),
    );
  }
}
