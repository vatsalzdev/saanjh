import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/features/welcome/presentation/privacy_notice_sheet.dart';
import 'package:dementia_care/features/welcome/presentation/widgets/role_card.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _WelcomeHeader(),
                  const SizedBox(height: 28),
                  const DemoDataBanner(),
                  const SizedBox(height: 28),
                  if (!ref.watch(privacyNoticeAcknowledgedProvider)) ...<Widget>[
                    _PrivacyConsentCard(
                      onReview: () => showPrivacyNotice(context),
                    ),
                    const SizedBox(height: 28),
                  ],
                  Text(
                    context.l10n.chooseRoleTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.chooseRoleSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      const double gap = 16;
                      final int columns = constraints.maxWidth >= 900
                          ? 3
                          : constraints.maxWidth >= 620
                          ? 2
                          : 1;
                      final double cardWidth =
                          (constraints.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: <Widget>[
                          SizedBox(
                            width: cardWidth,
                            child: RoleCard(
                              key: const Key('role-patient'),
                              icon: Icons.spa_outlined,
                              title: context.l10n.patientRoleTitle,
                              description:
                                  context.l10n.patientRoleDescription,
                              accentColor: AppColors.blushRose,
                              semanticsLabel: context.l10n.roleCardSemantics(
                                context.l10n.patientRoleTitle,
                              ),
                              onTap: () async {
                                final acknowledged = ref.read(privacyNoticeAcknowledgedProvider);
                                if (!acknowledged) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                ref
                                    .read(sessionControllerProvider.notifier)
                                    .enterPatientMode(patientId: samplePatientMeeraId);
                                if (context.mounted) context.go('/patient');
                              },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: RoleCard(
                              key: const Key('role-caregiver'),
                              icon: Icons.volunteer_activism_outlined,
                              title: context.l10n.caregiverRoleTitle,
                              description:
                                  context.l10n.caregiverRoleDescription,
                              accentColor: AppColors.brightLavender,
                              semanticsLabel: context.l10n.roleCardSemantics(
                                context.l10n.caregiverRoleTitle,
                              ),
                              onTap: () async {
                                final acknowledged = ref.read(privacyNoticeAcknowledgedProvider);
                                if (!acknowledged) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                final bool allowed =
                                    await ensureCaregiverAccess(context, ref);
                                if (!context.mounted || !allowed) {
                                  return;
                                }
                                ref
                                    .read(sessionControllerProvider.notifier)
                                    .signInCaregiver();
                                if (context.mounted) context.go('/caregiver');
                              },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: RoleCard(
                              key: const Key('role-doctor'),
                              icon: Icons.medical_services_outlined,
                              title: context.l10n.doctorRoleTitle,
                              description: context.l10n.doctorRoleDescription,
                              accentColor: AppColors.sunshineChampagne,
                              semanticsLabel: context.l10n.roleCardSemantics(
                                context.l10n.doctorRoleTitle,
                              ),
                              onTap: () async {
                                final acknowledged = ref.read(privacyNoticeAcknowledgedProvider);
                                if (!acknowledged) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                final bool allowed =
                                    await ensureCaregiverAccess(context, ref);
                                if (!context.mounted || !allowed) {
                                  return;
                                }
                                ref
                                    .read(sessionControllerProvider.notifier)
                                    .signInDoctor();
                                if (context.mounted) context.go('/doctor');
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      TextButton.icon(
                        onPressed: () => showPrivacyNotice(context),
                        icon: const Icon(Icons.privacy_tip_outlined),
                        label: Text(context.l10n.openPrivacyNotice),
                      ),
                      Text(
                        context.l10n.versionLabel(
                          context.l10n.appVersionNumber,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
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

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget mark = Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: AppColors.brightLavender,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.local_florist_outlined,
            color: AppColors.deepBerry,
            size: 40,
          ),
        );
        final Widget words = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                context.l10n.appTitle,
                style: theme.textTheme.displayLarge,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.appTagline,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        );

        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              mark,
              const SizedBox(height: 18),
              words,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            mark,
            const SizedBox(width: 22),
            Expanded(child: words),
          ],
        );
      },
    );
  }
}


class _PrivacyConsentCard extends StatelessWidget {
  const _PrivacyConsentCard({required this.onReview});

  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      key: const Key('privacy-consent-card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.privacy_tip_outlined, color: AppColors.deepBerry),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l10n.privacyConsentTitle, style: theme.textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.privacyConsentBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            _ConsentPoint(text: l10n.privacyConsentPointLocal),
            _ConsentPoint(text: l10n.privacyConsentPointPhotos),
            _ConsentPoint(text: l10n.privacyConsentPointControl),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('privacy-consent-review'),
              onPressed: onReview,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.privacyConsentReview),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  const _ConsentPoint({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.check_circle_outline, size: 18, color: AppColors.deepBerry),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
