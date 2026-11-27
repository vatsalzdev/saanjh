import 'package:dementia_care/core/audio/music_player.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/features/patient/presentation/widgets/patient_music_card.dart';
import 'package:dementia_care/features/welcome/presentation/privacy_notice_sheet.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/demo_data_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Patient Mode: a warm room with one gentle invitation, a small shelf of
/// other activities, optional music, and a caregiver exit that requires a PIN.
/// There is no login and no failure state.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  static const Map<GameType, Color> _gameColors = <GameType, Color>{
    GameType.memoryRecall: AppColors.gameMemory,
    GameType.whatsMissing: AppColors.gameMissing,
    GameType.whereDoesItBelong: AppColors.gameSorting,
    GameType.whoIsThis: AppColors.gameWho,
  };

  static const Map<GameType, IconData> _gameIcons = <GameType, IconData>{
    GameType.memoryRecall: Icons.auto_stories_rounded,
    GameType.whatsMissing: Icons.visibility_rounded,
    GameType.whereDoesItBelong: Icons.category_rounded,
    GameType.whoIsThis: Icons.people_alt_rounded,
  };

  static const List<GameType> _games = <GameType>[
    GameType.memoryRecall,
    GameType.whoIsThis,
    GameType.whatsMissing,
    GameType.whereDoesItBelong,
  ];

  Future<void> _leavePatientMode(BuildContext context, WidgetRef ref) async {
    final bool unlocked = await ensureCaregiverAccess(context, ref);
    if (!unlocked || !context.mounted) {
      return;
    }
    await ref.read(musicControllerProvider.notifier).stop();
    if (context.mounted) {
      ref.read(sessionControllerProvider.notifier).signOut();
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void onGameTap(GameType type) => context.go('/patient/game/${type.id}');

    return AppScaffold(
      title: context.l10n.appTitle,
      actions: <Widget>[
        Semantics(
          button: true,
          label: context.l10n.caregiverAreaButton,
          child: IconButton(
            key: const Key('patient-caregiver-button'),
            onPressed: () => _leavePatientMode(context, ref),
            icon: const Icon(Icons.lock_outline_rounded),
            tooltip: context.l10n.caregiverAreaButton,
          ),
        ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ColoredBox(
            color: AppColors.bgBase,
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
                    _GreetingCard(patientName: patient.name),
                    const SizedBox(height: AppMetrics.s6),
                    Semantics(
                      header: true,
                      child: Text(
                        context.l10n.patientBeginTitle,
                        style: AppTypography.heading,
                      ),
                    ),
                    const SizedBox(height: AppMetrics.s3),
                    _gameTile(context, _games.first, onGameTap),
                    const SizedBox(height: AppMetrics.s6),
                    Semantics(
                      header: true,
                      child: Text(
                        context.l10n.patientMoreActivitiesTitle,
                        style: AppTypography.heading,
                      ),
                    ),
                    const SizedBox(height: AppMetrics.s1),
                    Text(
                      context.l10n.patientMoreActivitiesSubtitle,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppMetrics.s4),
                    for (final GameType type in _games.skip(1)) ...<Widget>[
                      _gameTile(context, type, onGameTap),
                      const SizedBox(height: AppMetrics.s3),
                    ],
                    AsyncValueView<CareSettings>(
                      value: ref.watch(patientSettingsProvider(patient.id)),
                      onRetry: () =>
                          ref.invalidate(patientSettingsProvider(patient.id)),
                      builder: (CareSettings settings) =>
                          PatientMusicCard(settings: settings),
                    ),
                    const SizedBox(height: AppMetrics.s6),
                    const _HomeFooter(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _gameTile(
    BuildContext context,
    GameType gameType,
    void Function(GameType gameType) onGameTap,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppMetrics.primaryTarget),
      child: GameTile(
        key: Key('game-card-${gameType.id}'),
        title: gameTitle(context.l10n, gameType),
        description: gameDescription(context.l10n, gameType),
        icon: _gameIcons[gameType]!,
        color: _gameColors[gameType]!,
        onTap: () => onGameTap(gameType),
      ),
    );
  }
}

String _timeOfDayGreeting(BuildContext context) {
  final int hour = DateTime.now().hour;
  if (hour < 12) {
    return context.l10n.greetingMorning;
  }
  if (hour < 17) {
    return context.l10n.greetingAfternoon;
  }
  return context.l10n.greetingEvening;
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.patientName});

  final String patientName;

  static const List<String> _artwork = <String>[
    'assets/images/objects/diya.png',
    'assets/images/objects/flower.png',
    'assets/images/objects/chai_cup.png',
  ];

  @override
  Widget build(BuildContext context) {
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _timeOfDayGreeting(context),
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppMetrics.s2),
          Semantics(
            header: true,
            child: Text(
              context.l10n.patientGreeting(patientName),
              style: AppTypography.display,
            ),
          ),
          const SizedBox(height: AppMetrics.s2),
          Text(
            context.l10n.patientEncouragingMessage,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppMetrics.s4),
          ExcludeSemantics(
            child: Row(
              children: <Widget>[
                for (final String path in _artwork) ...<Widget>[
                  Image.asset(path, width: 56, height: 56),
                  const SizedBox(width: AppMetrics.s2),
                ],
              ],
            ),
          ),
        ],
      ),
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
            const DemoDataBadge(),
            SecondaryButton(
              label: context.l10n.openPrivacyNotice,
              icon: Icons.privacy_tip_outlined,
              onPressed: () => showPrivacyNotice(context),
            ),
          ],
        ),
        const SizedBox(height: AppMetrics.s3),
        Semantics(
          label: context.l10n.patientModeExitHint,
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 24,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppMetrics.s2),
              Expanded(
                child: Text(
                  context.l10n.patientModeExitHint,
                  style: AppTypography.label.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
