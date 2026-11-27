import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/utils/date_format.dart';
import 'package:dementia_care/core/utils/number_format.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/dashboard/domain/activity_series.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/charts/activity_charts.dart';
import 'package:dementia_care/shared/widgets/app_card.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:dementia_care/shared/widgets/metric_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The shared metrics and two charts used by both dashboards.
class PatientActivitySection extends ConsumerWidget {
  const PatientActivitySection({
    super.key,
    required this.patientId,
    required this.targetSessionsPerWeek,
    this.showNote = true,
  });

  final String patientId;
  final int targetSessionsPerWeek;
  final bool showNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<GameSession>> sessions = ref.watch(
      patientSessionsProvider(patientId),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.overviewTitle,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          AsyncValueView<List<GameSession>>(
            value: sessions,
            onRetry: () => ref.invalidate(patientSessionsProvider(patientId)),
            builder: (List<GameSession> items) {
              final PatientActivitySummary summary =
                  PatientActivitySummary.compute(
                    sessions: items,
                    now: DateTime.now(),
                    targetSessionsPerWeek: targetSessionsPerWeek,
                  );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: <Widget>[
                      MetricTile(
                        label: context.l10n.metricSessionsThisWeek,
                        value: summary.sessionsThisWeek.toString(),
                        accent: AppColors.blushRose,
                      ),
                      MetricTile(
                        label: context.l10n.metricResponseAccuracy,
                        value: formatPercent(context, summary.accuracy),
                        accent: AppColors.brightLavender,
                      ),
                      MetricTile(
                        label: context.l10n.metricAssistanceRate,
                        value: formatPercent(
                          context,
                          summary.assistanceRate,
                        ),
                        accent: AppColors.sunshineChampagne,
                      ),
                      MetricTile(
                        label: context.l10n.metricCompletionRate,
                        value: formatPercent(
                          context,
                          summary.completionRate,
                        ),
                        accent: AppColors.coralPeach,
                      ),
                      MetricTile(
                        label: context.l10n.metricEngagementIndicator,
                        value: context.l10n.engagementOutOf100(
                          summary.engagement.round(),
                        ),
                        accent: AppColors.royalPlum,
                      ),
                    ],
                  ),
                  if (showNote) ...<Widget>[
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.metricExplanationEngagement,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  Text(
                    context.l10n.chartActivityTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.last14Days,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SessionActivityChart(data: summary.last14Days),
                  const SizedBox(height: 26),
                  Text(
                    context.l10n.chartAccuracyTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.last14Days,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AccuracyActivityChart(data: summary.last14Days),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A compact list of the most recent sessions, with no scores or rankings.
class RecentSessionsSection extends ConsumerWidget {
  const RecentSessionsSection({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.activityTitle,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          AsyncValueView<List<GameSession>>(
            value: ref.watch(patientSessionsProvider(patientId)),
            onRetry: () => ref.invalidate(patientSessionsProvider(patientId)),
            builder: (List<GameSession> items) {
              if (items.isEmpty) {
                return Text(
                  context.l10n.noRecentSessions,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                );
              }
              final List<GameSession> recent = items.take(8).toList();
              return Column(
                children: <Widget>[
                  for (final GameSession session in recent)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: AppColors.brightLavender,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.spa_outlined,
                              size: 22,
                              color: AppColors.deepBerry,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  gameTitle(
                                    context.l10n,
                                    session.gameType,
                                  ),
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatDate(
                                    context,
                                    session.startTime,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              context.l10n.sessionQuestionsValue(
                                session.firstAttemptCorrect,
                                session.totalQuestions,
                              ),
                              textAlign: TextAlign.end,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Caregiver-facing settings editor. Saving applies to the next game start.
class CareSettingsEditor extends ConsumerStatefulWidget {
  const CareSettingsEditor({
    super.key,
    required this.settings,
    required this.onSaved,
  });

  final CareSettings settings;
  final VoidCallback onSaved;

  @override
  ConsumerState<CareSettingsEditor> createState() => _CareSettingsEditorState();
}

class _CareSettingsEditorState extends ConsumerState<CareSettingsEditor> {
  late CareSettings _draft = widget.settings;
  bool _saving = false;

  void _updateGame(GameType type, GameSettings updated) {
    setState(() {
      _draft = _draft.copyWith(
        games: <GameType, GameSettings>{
          ..._draft.games,
          type: updated,
        },
      );
    });
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).saveSettings(_draft);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.settingsSaveError)),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    ref.invalidate(patientSettingsProvider(_draft.patientId));
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.settingsSaved)),
    );
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.settingsTitle,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.caregiverSettingsNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceMuted,
            ),
          ),
          const SizedBox(height: 18),
          for (final GameType type in GameType.values) ...<Widget>[
            _GameSettingsTile(
              key: Key('settings-${type.id}'),
              type: type,
              settings: _draft.settingsFor(type),
              onChanged: (GameSettings updated) => _updateGame(type, updated),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 6),
          Text(
            context.l10n.observationTimeLabel(_draft.observationSeconds),
            style: theme.textTheme.titleSmall,
          ),
          Slider(
            key: const Key('settings-observation'),
            value: _draft.observationSeconds.toDouble(),
            min: 4,
            max: 20,
            divisions: 8,
            label: context.l10n.observationTimeLabel(
              _draft.observationSeconds,
            ),
            onChanged: (double value) {
              setState(() {
                _draft = _draft.copyWith(
                  observationSeconds: value.round(),
                );
              });
            },
          ),
          SwitchListTile(
            key: const Key('settings-still-mode'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.stillModeTitle),
            subtitle: Text(context.l10n.stillModeDescription),
            value: _draft.stillMode,
            onChanged: (bool value) {
              setState(() {
                _draft = _draft.copyWith(stillMode: value);
              });
            },
          ),
          SwitchListTile(
            key: const Key('settings-music'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.musicTitle),
            subtitle: Text(context.l10n.musicEnabledDescription),
            value: _draft.musicEnabled,
            onChanged: (bool value) {
              setState(() {
                _draft = _draft.copyWith(musicEnabled: value);
              });
            },
          ),
          const SizedBox(height: 14),
          Text(
            context.l10n.familyDisplayModeTitle,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<FamilyDisplayMode>(
            key: const Key('settings-family-mode'),
            initialValue: _draft.familyDisplayMode,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: <DropdownMenuItem<FamilyDisplayMode>>[
              DropdownMenuItem<FamilyDisplayMode>(
                value: FamilyDisplayMode.relationship,
                child: Text(context.l10n.familyDisplayModeRelationship),
              ),
              DropdownMenuItem<FamilyDisplayMode>(
                value: FamilyDisplayMode.name,
                child: Text(context.l10n.familyDisplayModeName),
              ),
            ],
            onChanged: (FamilyDisplayMode? value) {
              if (value == null) {
                return;
              }
              setState(() {
                _draft = _draft.copyWith(familyDisplayMode: value);
              });
            },
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            key: const Key('settings-save'),
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(context.l10n.saveButton),
          ),
        ],
      ),
    );
  }
}

class _GameSettingsTile extends StatelessWidget {
  const _GameSettingsTile({
    super.key,
    required this.type,
    required this.settings,
    required this.onChanged,
  });

  final GameType type;
  final GameSettings settings;
  final ValueChanged<GameSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brightIvory,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(gameTitle(context.l10n, type), style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          DropdownButtonFormField<Difficulty>(
            initialValue: settings.difficulty,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: <DropdownMenuItem<Difficulty>>[
              for (final Difficulty difficulty in Difficulty.values)
                DropdownMenuItem<Difficulty>(
                  value: difficulty,
                  child: Text(difficultyName(context.l10n, difficulty)),
                ),
            ],
            onChanged: (Difficulty? value) {
              if (value == null) {
                return;
              }
              onChanged(settings.copyWith(difficulty: value));
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                context.l10n.settingsGameQuestions(
                  settings.questionsPerSession,
                ),
                style: theme.textTheme.bodySmall,
              ),
              IconButton.outlined(
                onPressed: settings.questionsPerSession <= 3
                    ? null
                    : () => onChanged(
                        settings.copyWith(
                          questionsPerSession:
                              settings.questionsPerSession - 1,
                        ),
                      ),
                tooltip: context.l10n.decreaseQuestions,
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton.outlined(
                onPressed: settings.questionsPerSession >= 12
                    ? null
                    : () => onChanged(
                        settings.copyWith(
                          questionsPerSession:
                              settings.questionsPerSession + 1,
                        ),
                      ),
                tooltip: context.l10n.increaseQuestions,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
