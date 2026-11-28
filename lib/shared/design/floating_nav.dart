import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum NavDestination { home, games, memories, me }

/// The one floating pill used on the four main screens. Labels never move or
/// change; the current stop is filled with butter and marked as selected.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({required this.active, super.key});

  final NavDestination active;

  @override
  Widget build(BuildContext context) {
    const List<(NavDestination, String, IconData, String)> items =
        <(NavDestination, String, IconData, String)>[
          (NavDestination.home, '/', Icons.home_rounded, 'nav-home'),
          (
            NavDestination.games,
            '/games',
            Icons.sports_esports_rounded,
            'nav-games',
          ),
          (
            NavDestination.memories,
            '/reminiscence',
            Icons.photo_library_rounded,
            'nav-memories',
          ),
          (NavDestination.me, '/profile', Icons.person_rounded, 'nav-me'),
        ];

    final List<String> labels = <String>[
      context.l10n.navHome,
      context.l10n.navGames,
      context.l10n.navMemories,
      context.l10n.navMe,
    ];

    // A fixed slot keeps the scrollable body visible; it grows with system
    // text so the 20px labels still fit at 2x.
    final double navHeight = 88 * MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: navHeight,
      child: Center(
        child: Container(
          key: const Key('floating-nav'),
          width: double.infinity,
          padding: const EdgeInsets.all(AppMetrics.space1),
          constraints: const BoxConstraints(maxWidth: 560),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
            boxShadow: AppMetrics.blockShadow(AppColors.line),
          ),
          child: Row(
            children: <Widget>[
              for (int index = 0; index < items.length; index += 1)
                Expanded(
                  child: _NavItem(
                    label: labels[index],
                    icon: items[index].$3,
                    route: items[index].$2,
                    semanticKey: items[index].$4,
                    selected: items[index].$1 == active,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.route,
    required this.semanticKey,
    required this.selected,
  });

  final String label;
  final IconData icon;
  final String route;
  final String semanticKey;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        key: Key(semanticKey),
        onTap: () {
          if (!selected) {
            context.go(route);
          }
        },
        borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
        child: AnimatedContainer(
          duration: AppMetrics.pressDuration,
          constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
          decoration: BoxDecoration(
            color: selected ? AppColors.secondary : AppColors.surface,
            borderRadius: BorderRadius.circular(AppMetrics.pillRadius),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 24, color: AppColors.ink),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: AppTypography.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
