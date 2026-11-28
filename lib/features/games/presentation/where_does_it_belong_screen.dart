import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/l10n/object_names.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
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
import 'package:dementia_care/features/games/domain/object_category.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_chrome.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/shared/design/images.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class WhereDoesItBelongScreen extends ConsumerStatefulWidget {
  const WhereDoesItBelongScreen({
    super.key,
    required this.patientId,
    required this.settings,
  });

  final String patientId;
  final CareSettings settings;

  @override
  ConsumerState<WhereDoesItBelongScreen> createState() =>
      _WhereDoesItBelongScreenState();
}

class _WhereDoesItBelongScreenState
    extends ConsumerState<WhereDoesItBelongScreen> {
  late SessionRecorder _recorder;
  late List<SortingRound> _rounds;
  int _index = 0;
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
    final gameSettings = widget.settings.settingsFor(
      GameType.whereDoesItBelong,
    );
    _recorder = SessionRecorder(
      patientId: widget.patientId,
      gameType: GameType.whereDoesItBelong,
      difficulty: gameSettings.difficulty,
    );
    _rounds = GameQuestionBuilder.whereDoesItBelong(
      pool: objectCatalog,
      difficulty: gameSettings.difficulty,
      questionCount: gameSettings.questionsPerSession,
    );
    _index = 0;
    _round = _rounds.isEmpty
        ? null
        : RoundResolution(
            recorder: _recorder,
            correctOptionId: _rounds.first.object.categoryId.id,
          );
    _advancing = false;
    _leaving = false;
    _finished = false;
    _saving = false;
    _saveSucceeded = false;
  }

  void _choose(ObjectCategory category) {
    final RoundResolution? round = _round;
    if (round == null || !round.acceptsChoice) {
      return;
    }
    round.choose(category.id);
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
        _round = RoundResolution(
          recorder: _recorder,
          correctOptionId: _rounds[_index].object.categoryId.id,
        );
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
    final gameSettings = widget.settings.settingsFor(
      GameType.whereDoesItBelong,
    );
    final RoundFeedback? feedback = _round?.value;

    if (_rounds.isEmpty) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.whereDoesItBelong),
        onLeave: _goHome,
        child: GameEmptyPanel(onHome: _goHome),
      );
    }
    if (_finished) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.whereDoesItBelong),
        onLeave: _goHome,
        child: GameCompletionPanel(
          onHome: _goHome,
          onPlayAgain: () => setState(_start),
        ),
      );
    }

    final SortingRound currentRound = _rounds[_index];
    final String instruction = context.l10n.instructionSorting;
    final bool stillMode =
        widget.settings.stillMode || MediaQuery.disableAnimationsOf(context);

    return GamePageScaffold(
      title: gameTitle(context.l10n, GameType.whereDoesItBelong),
      onLeave: _leave,
      progressLabel: context.l10n.questionProgress(_index + 1, _rounds.length),
      instruction: instruction,
      onReplayInstruction: () =>
          replayGameInstruction(context, ref, instruction),
      showHint: _round?.showHint ?? false,
      onHint: _hint,
      child: GameRoundGlow(
        active: feedback != null && feedback.message != FeedbackMessage.none,
        color: AppColors.gameSorting,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _FallingObject(
              key: ValueKey<int>(_index),
              object: currentRound.object,
              stillMode: stillMode,
              duration: gameSettings.difficulty.sortingFallDuration,
            ),
            const SizedBox(height: 16),
            GameChoiceGrid(
              maxColumns: 2,
              children: <Widget>[
                for (int i = 0; i < currentRound.baskets.length; i++)
                  GameStagger(
                    index: i,
                    child: _basket(
                      currentRound.baskets[i],
                      feedback,
                      stillMode,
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

  Widget _basket(
    ObjectCategory category,
    RoundFeedback? feedback,
    bool stillMode,
  ) {
    final bool revealed = feedback?.isRevealed ?? false;
    final String? correctId = feedback?.correctOptionId;
    final bool highlighted = revealed && correctId == category.id;
    final bool disabled = revealed
        ? correctId != category.id
        : (feedback?.disabledOptionIds.contains(category.id) ?? false);
    return GameChoiceCard(
      key: Key('basket-${category.id}'),
      label: objectCategoryName(context.l10n, category),
      correctLabel: context.l10n.correctAnswerLabel,
      disabled: disabled,
      highlighted: highlighted,
      onTap: () => _choose(category),
    );
  }
}

/// Slow, constant falling motion with no timer, score or failure. The object
/// simply rests at the bottom if the person needs more time.
class _FallingObject extends StatefulWidget {
  const _FallingObject({
    super.key,
    required this.object,
    required this.stillMode,
    required this.duration,
  });

  final GameObject object;
  final bool stillMode;
  final Duration duration;

  @override
  State<_FallingObject> createState() => _FallingObjectState();
}

class _FallingObjectState extends State<_FallingObject>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.stillMode) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _FallingObject oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stillMode && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      height: 230,
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double travel = (constraints.maxHeight - 150).clamp(
            0,
            double.infinity,
          );
          return AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return Transform.translate(
                offset: Offset(0, _controller.value * travel),
                child: child,
              );
            },
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Image.asset(
                        widget.object.assetPath,
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                        errorBuilder: imageLoadFallback,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localizedObjectName(context.l10n, widget.object.nameKey),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
