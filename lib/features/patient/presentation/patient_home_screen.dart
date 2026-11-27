import 'package:dementia_care/core/audio/music_player.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/features/patient/presentation/widgets/game_launch_card.dart';
import 'package:dementia_care/features/patient/presentation/widgets/patient_music_card.dart';
import 'package:dementia_care/features/welcome/presentation/privacy_notice_sheet.dart';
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
    GameType.memoryRecall: AppColors.blushRose,
    GameType.whoIsThis: AppColors.brightLavender,
    GameType.whatsMissing: AppColors.sunshineChampagne,
    GameType.whereDoesItBelong: AppColors.coralPeach,
  };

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
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _OrientationRow(
                    onCaregiverTap: () => _leavePatientMode(context, ref),
                  ),
                  const SizedBox(height: 28),
                  AsyncValueView<Patient?>(
                    value: ref.watch(demoPatientProvider),
                    onRetry: () => ref.invalidate(demoPatientProvider),
                    builder: (Patient? patient) {
                      if (patient == null) {
                        return EmptyStateView(
                          title: context.l10n.noDataYet,
                          body: context.l10n.errorGeneric,
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _GreetingSection(patientName: patient.name),
                          const SizedBox(height: 34),
                          Semantics(
                            header: true,
                            child: Text(
                              context.l10n.patientBeginTitle,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GameLaunchCard(
                            key: const Key('game-card-memory_recall'),
                            gameType: GameType.memoryRecall,
                            accentColor: _gameColors[GameType.memoryRecall]!,
                            style: GameLaunchStyle.hero,
                            onTap: () => context.go(
                              '/patient/game/${GameType.memoryRecall.id}',
                            ),
                          ),
                          const SizedBox(height: 34),
                          _ActivityShelf(
                            gameColors: _gameColors,
                            onGameTap: (GameType type) => context.go(
                              '/patient/game/${type.id}',
                            ),
                          ),
                          const SizedBox(height: 28),
                          AsyncValueView<CareSettings>(
                            value: ref.watch(
                              patientSettingsProvider(patient.id),
                            ),
                            onRetry: () => ref.invalidate(
                              patientSettingsProvider(patient.id),
                            ),
                            builder: (CareSettings settings) =>
                                PatientMusicCard(settings: settings),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  const _HomeFooter(),
                ],
              ),
            ),
          ),
        ),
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

class _OrientationRow extends StatelessWidget {
  const _OrientationRow({required this.onCaregiverTap});

  final VoidCallback onCaregiverTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      children: <Widget>[
        Semantics(
          header: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Image.asset(
                    'assets/images/objects/flower.png',
                    width: 26,
                    height: 26,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _timeOfDayGreeting(context),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const Key('patient-caregiver-button'),
          onPressed: onCaregiverTap,
          icon: const Icon(Icons.lock_outline_rounded, size: 22),
          label: Text(context.l10n.caregiverAreaButton),
        ),
      ],
    );
  }
}

class _GreetingSection extends StatelessWidget {
  const _GreetingSection({required this.patientName});

  final String patientName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 700;
        final Widget words = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                context.l10n.patientGreeting(patientName),
                style: theme.textTheme.displayLarge,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.patientEncouragingMessage,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        );
        final Widget artwork = _GreetingArtwork(height: wide ? 176 : 112);

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: words),
              const SizedBox(width: 28),
              SizedBox(width: 248, child: artwork),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            words,
            const SizedBox(height: 20),
            artwork,
          ],
        );
      },
    );
  }
}

class _GreetingArtwork extends StatelessWidget {
  const _GreetingArtwork({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    const List<String> paths = <String>[
      'assets/images/objects/diya.png',
      'assets/images/objects/flower.png',
      'assets/images/objects/chai_cup.png',
    ];
    final double imageSize = height >= 160 ? 96 : 68;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.blushRose,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Center(
        child: ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final String path in paths) ...<Widget>[
                  Image.asset(path, width: imageSize, height: imageSize),
                  if (path != paths.last) SizedBox(width: imageSize * 0.14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityShelf extends StatelessWidget {
  const _ActivityShelf({
    required this.gameColors,
    required this.onGameTap,
  });

  final Map<GameType, Color> gameColors;
  final void Function(GameType gameType) onGameTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const List<GameType> games = <GameType>[
      GameType.whoIsThis,
      GameType.whatsMissing,
      GameType.whereDoesItBelong,
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gap = 16;
        final bool twoColumns = constraints.maxWidth >= 780;
        final double cardWidth = twoColumns
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                context.l10n.patientMoreActivitiesTitle,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.patientMoreActivitiesSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (int index = 0; index < games.length; index += 1)
                  SizedBox(
                    width: twoColumns && index == games.length - 1
                        ? constraints.maxWidth
                        : cardWidth,
                    child: GameLaunchCard(
                      key: Key('game-card-${games[index].id}'),
                      gameType: games[index],
                      accentColor: gameColors[games[index]]!,
                      onTap: () => onGameTap(games[index]),
                    ),
                  ),
              ],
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
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const DemoDataBadge(),
              TextButton.icon(
                onPressed: () => showPrivacyNotice(context),
                icon: const Icon(Icons.privacy_tip_outlined, size: 22),
                label: Text(context.l10n.openPrivacyNotice),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: AppColors.onSurfaceMuted,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  context.l10n.patientModeExitHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
