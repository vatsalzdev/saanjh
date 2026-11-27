import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: AppColors.blushRose,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.explore_off_outlined,
                      size: 38,
                      color: AppColors.deepBerry,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.pageNotFoundTitle,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.pageNotFoundBody,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const Icon(Icons.home_outlined),
                    label: Text(context.l10n.backToWelcome),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
