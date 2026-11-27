import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/l10n/object_names.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/games/application/game_question_builder.dart';
import 'package:dementia_care/features/games/application/round_resolution.dart';
import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/game_rounds.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_chrome.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Phase { observe, question }

class MemoryRecallScreen extends ConsumerStatefulWidget {
  const MemoryRecallScreen({
    super.key,
    required this.patientId,
    required this.settings,
  });

  final String patientId;
  final CareSettings settings;

  @override
  ConsumerState<MemoryRecallScreen> createState() => _MemoryRecallScreenState();
}

class _MemoryRecallScreenState extends ConsumerState<MemoryRecallScreen> {
  late SessionRecorder _recorder;
  late List<MemoryRound> _rounds;
  int _index = 0;
  _Phase _phase = _Phase.observe;
  RoundResolution? _round;
  bool _advancing = false;
  bool _leaving = false;
  bool _finished = false;
  bool _saving = false;
  bool _saveSucceeded = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final gameSettings = widget.settings.settingsFor(GameType.memoryRecall);
    _recorder = SessionRecorder(
      patientId: widget.patientId,
      gameType: GameType.memoryRecall,
      difficulty: gameSettings.difficulty,
    );
    _rounds = GameQuestionBuilder.memoryRecall(
      pool: objectCatalog,
      difficulty: gameSettings.difficulty,
      questionCount: gameSettings.questionsPerSession,
    );
    _index = 0;
    _phase = _Phase.observe;
    _round = null;
    _advancing = false;
    _leaving = false;
    _finished = false;
    _saving = false;
    _saveSucceeded = false;
  }

  void _onReady() {
    setState(() {
      _phase = _Phase.question;
      _round = RoundResolution(
        recorder: _recorder,
        correctOptionId: _rounds[_index].target.id,
      );
    });
  }

  void _choose(GameObject object) {
    final RoundResolution? round = _round;
    if (round == null || !round.acceptsChoice) {
      return;
    }
    round.choose(object.id);
    setState(() {});
  }

  void _hint() {
    if (_round?.useHint() ?? false) {
      setState(() {});
    }
  }

  Future<void> _next() async {
    if (_advancing || !(_round?.resolved ?? false)) {
      return;
    }
    _advancing = true;
    try {
      if (_index >= _rounds.length - 1) {
        final bool saved = await _save(CompletionStatus.completed);
        if (!mounted || !saved) {
          return;
        }
        setState(() => _finished = true);
        return;
      }
      setState(() {
        _index += 1;
        _phase = _Phase.observe;
        _round = null;
      });
    } finally {
      _advancing = false;
    }
  }

  Future<bool> _save(CompletionStatus status) async {
    if (_saveSucceeded) {
      return true;
    }
    if (_saving) {
      return false;
    }
    _saving = true;
    try {
      final GameSession session = _recorder.build(completionStatus: status);
      await ref.read(sessionRepositoryProvider).saveSession(session);
      _saveSucceeded = true;
      return true;
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.gameSaveError)));
      }
      return false;
    } finally {
      _saving = false;
    }
  }

  Future<void> _goHome() async {
    if (!await _save(CompletionStatus.exitedEarly)) {
      return;
    }
    if (!mounted) {
      return;
    }
    context.go('/patient');
  }

  Future<void> _leave() async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    try {
      if (!await confirmLeaveGame(context)) {
        return;
      }
      if (!await _save(CompletionStatus.exitedEarly)) {
        return;
      }
      if (!mounted) {
        return;
      }
      context.go('/patient');
    } finally {
      _leaving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final RoundResolution? round = _round;
    final RoundFeedback? feedback = round?.value;
    final bool observing = _phase == _Phase.observe;

    if (_rounds.isEmpty) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.memoryRecall),
        onLeave: _goHome,
        child: GameEmptyPanel(onHome: _goHome),
      );
    }
    if (_finished) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.memoryRecall),
        onLeave: _goHome,
        child: GameCompletionPanel(
          onHome: _goHome,
          onPlayAgain: () => setState(_start),
        ),
      );
    }

    final MemoryRound currentRound = _rounds[_index];
    final String instruction = observing
        ? context.l10n.instructionMemoryRecallObserve
        : context.l10n.instructionMemoryRecallQuestion;

    return GamePageScaffold(
      title: gameTitle(context.l10n, GameType.memoryRecall),
      onLeave: _leave,
      progressLabel: observing
          ? null
          : context.l10n.questionProgress(_index + 1, _rounds.length),
      instruction: instruction,
      onReplayInstruction: () =>
          replayGameInstruction(context, ref, instruction),
      showHint: !observing && (round?.showHint ?? false),
      onHint: _hint,
      child: GameRoundGlow(
        active: feedback != null && feedback.message != FeedbackMessage.none,
        color: AppColors.gameMemory,
        child: observing
            ? ObservationPanel(
                objects: currentRound.shownObjects,
                seconds: widget.settings.observationSeconds,
                onReady: _onReady,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    context.l10n.takeYourTime,
                    style: AppTypography.body.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GameChoiceGrid(
                    children: <Widget>[
                      for (int i = 0; i < currentRound.choices.length; i++)
                        GameStagger(
                          index: i,
                          child: _objectChoice(
                            currentRound.choices[i],
                            feedback,
                          ),
                        ),
                    ],
                  ),
                  if (feedback != null &&
                      feedback.message != FeedbackMessage.none) ...<Widget>[
                    const SizedBox(height: 18),
                    FeedbackPanel(
                      message: feedback.message,
                      isLast: _index == _rounds.length - 1,
                      onNext: _next,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _objectChoice(GameObject object, RoundFeedback? feedback) {
    final bool revealed = feedback?.isRevealed ?? false;
    final bool highlighted = revealed && feedback!.correctOptionId == object.id;
    final bool disabled = revealed
        ? feedback!.correctOptionId != object.id
        : (feedback?.disabledOptionIds.contains(object.id) ?? false);
    return GameChoiceCard(
      key: Key('memory-choice-${object.id}'),
      label: localizedObjectName(context.l10n, object.nameKey),
      imageAssetPath: object.assetPath,
      disabled: disabled,
      highlighted: highlighted,
      correctLabel: context.l10n.correctAnswerLabel,
      onTap: () => _choose(object),
    );
  }
}

/// Friendly panel for a game that cannot start, never an error screen.
class GameEmptyPanel extends StatelessWidget {
  const GameEmptyPanel({
    super.key,
    required this.onHome,
    this.title,
    this.body,
  });

  final VoidCallback onHome;
  final String? title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 36),
        const Icon(Icons.spa_outlined, size: 56, color: AppColors.royalPlum),
        const SizedBox(height: 16),
        Text(
          title ?? context.l10n.gameNoQuestionsTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 10),
        Text(
          body ?? context.l10n.gameNoQuestionsBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onHome,
          icon: const Icon(Icons.home_outlined),
          label: Text(context.l10n.homeButton),
        ),
      ],
    );
  }
}
