import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/shared/design/floating_nav.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Predictable page chrome: same padding, same heading, same actions everywhere.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    this.actions = const <Widget>[],
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.navDestination,
    this.showBackButton = false,
    this.showProfileAction = true,
    this.onBack,
    this.scrollable = true,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final NavDestination? navDestination;
  final bool showBackButton;
  final bool showProfileAction;
  final VoidCallback? onBack;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: title,
        actions: actions,
        automaticallyImplyLeading: showBackButton,
        showProfileAction: showProfileAction,
        onBack: onBack,
      ),
      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(
                padding: AppMetrics.screenPadding,
                child: body,
              )
            : Padding(
                padding: AppMetrics.screenPadding,
                child: SizedBox.expand(child: body),
              ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar ??
          (navDestination == null
              ? null
              : FloatingNavBar(active: navDestination!)),
    );
  }
}

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    required this.title,
    this.actions = const <Widget>[],
    this.automaticallyImplyLeading = false,
    this.showProfileAction = true,
    this.onBack,
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;
  final bool showProfileAction;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(AppMetrics.s12 + AppMetrics.s6);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.bgRaised,
      foregroundColor: AppColors.textPrimary,
      iconTheme: const IconThemeData(size: 32, color: AppColors.textPrimary),
      title: Text(
        title,
        style: AppTypography.heading.copyWith(color: AppColors.textPrimary),
      ),
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: automaticallyImplyLeading
          ? Semantics(
              button: true,
              label: context.l10n.backButton,
              child: Container(
                key: const Key('app-back-button'),
                width: AppMetrics.minTouchTarget,
                height: AppMetrics.minTouchTarget,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.ambientShadow,
                      offset: const Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 22,
                    color: AppColors.ink,
                  ),
                  tooltip: context.l10n.backButton,
                  padding: EdgeInsets.zero,
                  onPressed: onBack ?? () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
              ),
            )
          : null,
      actions: <Widget>[
        ...actions,
        if (showProfileAction)
          Semantics(
            button: true,
            label: context.l10n.profileTitle,
            child: IconButton(
              key: const Key('profile-button'),
              icon: const Icon(Icons.person),
              tooltip: context.l10n.profileTitle,
              onPressed: () => context.go('/profile'),
            ),
          ),
      ],
    );
  }
}

/// Confirmation sheet used before any destructive or privacy-affecting action.
Future<bool?> showConfirmSheet({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) => SafeArea(
      child: Padding(
        padding: AppMetrics.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: AppTypography.heading),
            const SizedBox(height: AppMetrics.s3),
            Text(message, style: AppTypography.body),
            const SizedBox(height: AppMetrics.s8),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(!destructive),
              child: Text(destructive ? cancelLabel : confirmLabel),
            ),
            const SizedBox(height: AppMetrics.s3),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(destructive),
              style: destructive
                  ? OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    )
                  : null,
              child: Text(destructive ? confirmLabel : cancelLabel),
            ),
          ],
        ),
      ),
    ),
  );
}
