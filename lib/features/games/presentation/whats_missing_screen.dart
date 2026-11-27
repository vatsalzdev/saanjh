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
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_chrome.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Phase { observe, question }

class WhatsMissingScreen extends ConsumerStatefulWidget {
  const WhatsMissingScreen({
    super.key,
    required this.patientId,
    required this.settings,
  });

  final String patientId;
  final CareSettings settings;

  @override
  ConsumerState<WhatsMissingScreen> createState() => _WhatsMissingScreenState();
}

class _WhatsMissingScreenState extends ConsumerState<WhatsMissingScreen> {
  late SessionRecorder _recorder;
  late List<MissingRound> _rounds;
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
    final gameSettings = widget.settings.settingsFor(GameType.whatsMissing);
    _recorder = SessionRecorder(
      patientId: widget.patientId,
      gameType: GameType.whatsMissing,
      difficulty: gameSettings.difficulty,
    );
    _rounds = GameQuestionBuilder.whatsMissing(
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
        correctOptionId: _rounds[_index].missing.id,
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
        title: gameTitle(context.l10n, GameType.whatsMissing),
        onLeave: _goHome,
        child: GameEmptyPanel(onHome: _goHome),
      );
    }
    if (_finished) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.whatsMissing),
        onLeave: _goHome,
        child: GameCompletionPanel(
          onHome: _goHome,
          onPlayAgain: () => setState(_start),
        ),
      );
    }

    final MissingRound currentRound = _rounds[_index];
    final String instruction = observing
        ? context.l10n.instructionMemoryRecallObserve
        : context.l10n.instructionWhatsMissing;

    return GamePageScaffold(
      title: gameTitle(context.l10n, GameType.whatsMissing),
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
        color: AppColors.gameMissing,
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
                      for (int i = 0; i < currentRound.shownObjects.length; i++)
                        if (currentRound.shownObjects[i].id !=
                            currentRound.missing.id)
                          GameStagger(
                            index: i,
                            child: GameChoiceCard(
                              label: localizedObjectName(
                                context.l10n,
                                currentRound.shownObjects[i].nameKey,
                              ),
                              imageAssetPath:
                                  currentRound.shownObjects[i].assetPath,
                              onTap: () {},
                              interactive: false,
                              imageSize: 84,
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  GameChoiceGrid(
                    children: <Widget>[
                      for (int i = 0; i < currentRound.choices.length; i++)
                        GameStagger(
                          index: i,
                          child: _choice(currentRound.choices[i], feedback),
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

  Widget _choice(GameObject object, RoundFeedback? feedback) {
    final bool revealed = feedback?.isRevealed ?? false;
    final bool highlighted = revealed && feedback!.correctOptionId == object.id;
    final bool disabled = revealed
        ? feedback!.correctOptionId != object.id
        : (feedback?.disabledOptionIds.contains(object.id) ?? false);
    return GameChoiceCard(
      key: Key('missing-choice-${object.id}'),
      label: localizedObjectName(context.l10n, object.nameKey),
      imageAssetPath: object.assetPath,
      disabled: disabled,
      highlighted: highlighted,
      correctLabel: context.l10n.correctAnswerLabel,
      onTap: () => _choose(object),
    );
  }
}
