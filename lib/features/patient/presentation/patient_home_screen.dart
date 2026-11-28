import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/games/presentation/game_catalog.dart';
import 'package:dementia_care/features/patient/application/daily_mood.dart';
import 'package:dementia_care/features/patient/application/export_data.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:dementia_care/features/patient/presentation/widgets/patient_music_card.dart';
import 'package:dementia_care/features/patient/presentation/widgets/sky_card.dart';
import 'package:dementia_care/shared/charts/progress_chart.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/privacy_consent_card.dart';
import 'package:dementia_care/shared/widgets/privacy_notice_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Patient Mode: a daily greeting and mood check-in, five games and Memory
/// Lane front and centre, a visible streak, and a seven-day progress card.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    String patientId,
  ) async {
    try {
      await ref.read(exportDataServiceProvider).share(patientId);
    } on Object {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool acknowledged = ref.watch(privacyNoticeAcknowledgedProvider);

    return AppScaffold(
      title: context.l10n.appTitle,
      navDestination: NavDestination.home,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.exportData,
          child: IconButton(
            key: const Key('export-data-button'),
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: context.l10n.exportData,
            onPressed: () {
              final String? patientId = ref
                  .read(sessionControllerProvider)
                  .patientId;
              if (patientId != null) {
                _export(context, ref, patientId);
              }
            },
          ),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: AsyncValueView<Patient?>(
            value: ref.watch(demoPatientProvider),
            onRetry: () => ref.invalidate(demoPatientProvider),
            builder: (Patient? patient) {
              if (patient == null) {
                return EmptyState(
                  icon: Icons.spa_outlined,
                  title: context.l10n.noDataYet,
                  message: context.l10n.errorGeneric,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _DailyCheckInCard(patient: patient),
                  const SizedBox(height: AppMetrics.s4),
                  if (!acknowledged) ...<Widget>[
                    PrivacyConsentCard(
                      onReview: () => showPrivacyNotice(context),
                    ),
                    const SizedBox(height: AppMetrics.s4),
                  ],
                  const _StreakSection(),
                  const SizedBox(height: AppMetrics.s4),
                  AsyncValueView<CareSettings>(
                    value: ref.watch(patientSettingsProvider(patient.id)),
                    onRetry: () =>
                        ref.invalidate(patientSettingsProvider(patient.id)),
                    builder: (CareSettings settings) =>
                        PatientMusicCard(settings: settings),
                  ),
                  const SizedBox(height: AppMetrics.s4),
                  const _HomeFooter(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

}

class _DailyCheckInCard extends ConsumerWidget {
  const _DailyCheckInCard({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime now = DateTime.now();
    final String greeting = switch (now.hour) {
      < 12 => context.l10n.greetingMorning,
      < 17 => context.l10n.greetingAfternoon,
      _ => context.l10n.greetingEvening,
    };
    final String localeName = Localizations.localeOf(context).toString();
    final String date =
        '${DateFormat.E(localeName).format(now)}, ${DateFormat.yMMMd(localeName).format(now)}';
    final DailyMood? selected = ref.watch(dailyMoodProvider);

    return Column(
      key: const Key('daily-check-in'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SkyCard(heading: '$greeting, ${patient.name}', date: date),
        const SizedBox(height: AppMetrics.space2),
        Semantics(
          header: true,
          child: Text(
            context.l10n.dailyCheckInTitle,
            style: AppTypography.label.copyWith(color: AppColors.ink2),
          ),
        ),
        const SizedBox(height: AppMetrics.space1),
        Row(
          children: <Widget>[
            for (final DailyMood mood in DailyMood.values) ...<Widget>[
              if (mood != DailyMood.values.first)
                const SizedBox(width: AppMetrics.space2),
              Expanded(child: _moodButton(context, ref, mood, selected)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _moodButton(
    BuildContext context,
    WidgetRef ref,
    DailyMood mood,
    DailyMood? selected,
  ) {
    final bool isSelected = selected == mood;
    final String label = switch (mood) {
      DailyMood.happy => context.l10n.moodHappy,
      DailyMood.okay => context.l10n.moodOkay,
      DailyMood.sad => context.l10n.moodSad,
    };
    final String emoji = switch (mood) {
      DailyMood.happy => '😊',
      DailyMood.okay => '😐',
      DailyMood.sad => '😔',
    };

    return Semantics(
      button: true,
      selected: isSelected,
      label: isSelected ? '$label. ${context.l10n.moodSaved}' : label,
      child: InkWell(
        key: Key('mood-${mood.name}'),
        borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
        onTap: () async {
          await ref.read(dailyMoodProvider.notifier).select(mood);
        },
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppMetrics.primaryTarget,
          ),
          padding: const EdgeInsets.symmetric(vertical: AppMetrics.s2),
          decoration: BoxDecoration(
            color: isSelected ? _moodColor(mood) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppMetrics.chipRadius),
            border: Border.all(
              color: isSelected ? AppColors.ink : AppColors.line,
              width: isSelected ? 4 : 2,
            ),
            boxShadow: isSelected
                ? AppMetrics.blockShadow(_moodEdge(mood))
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: Text(emoji, style: const TextStyle(fontSize: 30)),
              ),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _moodColor(DailyMood mood) => switch (mood) {
    DailyMood.happy => AppColors.moodHappy,
    DailyMood.okay => AppColors.moodOkay,
    DailyMood.sad => AppColors.moodSad,
  };

  Color _moodEdge(DailyMood mood) => switch (mood) {
    DailyMood.happy => AppColors.successEdge,
    DailyMood.okay => AppColors.secondaryEdge,
    DailyMood.sad => AppColors.gameMemoryEdge,
  };
}

class _StreakSection extends ConsumerWidget {
  const _StreakSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<ProgressSnapshot>(
      value: ref.watch(progressProvider),
      onRetry: () => ref.invalidate(progressProvider),
      builder: (ProgressSnapshot progress) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (progress.streak > 0)
              BigCard(
                key: const Key('streak-banner'),
                color: AppColors.supportLavender,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 36,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(width: AppMetrics.s3),
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          context.l10n.streakLabel(progress.streak),
                          maxLines: 2,
                          style: AppTypography.heading.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppMetrics.space2),
            BigCard(
              key: const Key('week-row'),
              child: WeekProgressChart(days: progress.lastSevenDays),
            ),
            const SizedBox(height: AppMetrics.space2),
            PrimaryButton(
              key: const Key('play-today-prompt'),
              label: context.l10n.playTodaysGame,
              icon: Icons.play_arrow_rounded,
              onPressed: () =>
                  context.go('/patient/game/${GameCatalog.types.first.id}'),
            ),
          ],
        );
      },
    );
  }
}

class _HomeFooter extends StatelessWidget {
  const _HomeFooter();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Divider(height: 1),
        const SizedBox(height: AppMetrics.s4),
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
          ],
        ),
      ],
    );
  }
}
