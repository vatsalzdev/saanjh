import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/sample/sample_data.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:dementia_care/features/welcome/presentation/privacy_notice_sheet.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// First screen. Three large, predictably placed role cards with one stable
/// game-category colour each. All access checks and routes are unchanged.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool acknowledged = ref.watch(privacyNoticeAcknowledgedProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: SingleChildScrollView(
              padding: AppMetrics.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _WelcomeHeader(),
                  const SizedBox(height: AppMetrics.s6),
                  const DemoDataBanner(),
                  const SizedBox(height: AppMetrics.s6),
                  if (!acknowledged) ...<Widget>[
                    _PrivacyConsentCard(
                      onReview: () => showPrivacyNotice(context),
                    ),
                    const SizedBox(height: AppMetrics.s6),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      context.l10n.chooseRoleTitle,
                      style: AppTypography.heading,
                    ),
                  ),
                  const SizedBox(height: AppMetrics.s2),
                  Text(
                    context.l10n.chooseRoleSubtitle,
                    style: AppTypography.label.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppMetrics.s6),
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      const double gap = AppMetrics.s4;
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
                            child: GameTile(
                              key: const Key('role-patient'),
                              icon: Icons.spa_outlined,
                              title: context.l10n.patientRoleTitle,
                              description:
                                  context.l10n.patientRoleDescription,
                              color: AppColors.gameMemory,
                              onTap: () async {
                                if (!ref.read(privacyNoticeAcknowledgedProvider)) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                ref
                                    .read(sessionControllerProvider.notifier)
                                    .enterPatientMode(
                                      patientId: samplePatientMeeraId,
                                    );
                                if (context.mounted) context.go('/patient');
                              },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: GameTile(
                              key: const Key('role-caregiver'),
                              icon: Icons.volunteer_activism_outlined,
                              title: context.l10n.caregiverRoleTitle,
                              description:
                                  context.l10n.caregiverRoleDescription,
                              color: AppColors.gameMissing,
                              onTap: () async {
                                if (!ref.read(privacyNoticeAcknowledgedProvider)) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                final bool allowed =
                                    await ensureCaregiverAccess(context, ref);
                                if (!context.mounted || !allowed) return;
                                ref
                                    .read(sessionControllerProvider.notifier)
                                    .signInCaregiver();
                                if (context.mounted) context.go('/caregiver');
                              },
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: GameTile(
                              key: const Key('role-doctor'),
                              icon: Icons.medical_services_outlined,
                              title: context.l10n.doctorRoleTitle,
                              description: context.l10n.doctorRoleDescription,
                              color: AppColors.gameWho,
                              onTap: () async {
                                if (!ref.read(privacyNoticeAcknowledgedProvider)) {
                                  await showPrivacyNotice(context);
                                  return;
                                }
                                final bool allowed =
                                    await ensureCaregiverAccess(context, ref);
                                if (!context.mounted || !allowed) return;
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
                  const SizedBox(height: AppMetrics.s8),
                  Wrap(
                    spacing: AppMetrics.s3,
                    runSpacing: AppMetrics.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SecondaryButton(
                        label: context.l10n.openPrivacyNotice,
                        icon: Icons.privacy_tip_outlined,
                        onPressed: () => showPrivacyNotice(context),
                      ),
                      Text(
                        context.l10n.versionLabel(
                          context.l10n.appVersionNumber,
                        ),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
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
    final Widget mark = Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: AppColors.supportLavender,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.local_florist_outlined,
        color: AppColors.textPrimary,
        size: 44,
      ),
    );
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(context.l10n.appTitle, style: AppTypography.display),
        ),
        const SizedBox(height: AppMetrics.s2),
        Text(
          context.l10n.appTagline,
          style: AppTypography.body.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              mark,
              const SizedBox(height: AppMetrics.s4),
              words,
            ],
          );
        }
        return Row(
          children: <Widget>[
            mark,
            const SizedBox(width: AppMetrics.s6),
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
    final AppLocalizations l10n = context.l10n;
    return BigCard(
      key: const Key('privacy-consent-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.privacy_tip_outlined,
                size: 32,
                color: AppColors.primary500,
              ),
              const SizedBox(width: AppMetrics.s3),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.privacyConsentTitle, style: AppTypography.title),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppMetrics.s3),
          Text(l10n.privacyConsentBody, style: AppTypography.body),
          const SizedBox(height: AppMetrics.s3),
          _ConsentPoint(text: l10n.privacyConsentPointLocal),
          _ConsentPoint(text: l10n.privacyConsentPointPhotos),
          _ConsentPoint(text: l10n.privacyConsentPointControl),
          const SizedBox(height: AppMetrics.s4),
          PrimaryButton(
            key: const Key('privacy-consent-review'),
            label: l10n.privacyConsentReview,
            icon: Icons.arrow_forward_rounded,
            onPressed: onReview,
          ),
        ],
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  const _ConsentPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppMetrics.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle_outline,
              size: 26,
              color: AppColors.primary500,
            ),
          ),
          const SizedBox(width: AppMetrics.s2),
          Expanded(child: Text(text, style: AppTypography.label)),
        ],
      ),
    );
  }
}
