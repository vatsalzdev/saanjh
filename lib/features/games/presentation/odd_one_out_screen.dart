import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/games/application/round_resolution.dart';
import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/object_catalog.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_chrome.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/shared/design/images.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Four copies of one catalog picture; one is turned a little. Re-using the
/// shared catalog keeps every image local and every round visually calm.
class OddOneOutRound {
  const OddOneOutRound({required this.object, required this.oddIndex});

  final GameObject object;
  final int oddIndex;
}

List<OddOneOutRound> buildOddOneOutRounds({
  required int count,
  List<GameObject> pool = objectCatalog,
}) {
  if (count <= 0 || pool.isEmpty) {
    return const <OddOneOutRound>[];
  }
  return List<OddOneOutRound>.generate(
    count,
    (int index) => OddOneOutRound(
      object: pool[(index * 7) % pool.length],
      oddIndex: index % 4,
    ),
  );
}

class OddOneOutScreen extends ConsumerStatefulWidget {
  const OddOneOutScreen({
    super.key,
    required this.patientId,
    required this.settings,
  });

  final String patientId;
  final CareSettings settings;

  @override
  ConsumerState<OddOneOutScreen> createState() => _OddOneOutScreenState();
}

class _OddOneOutScreenState extends ConsumerState<OddOneOutScreen> {
  late SessionRecorder _recorder;
  late List<OddOneOutRound> _rounds;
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
    final GameSettings gameSettings = widget.settings.settingsFor(
      GameType.oddOneOut,
    );
    _recorder = SessionRecorder(
      patientId: widget.patientId,
      gameType: GameType.oddOneOut,
      difficulty: gameSettings.difficulty,
    );
    _rounds = buildOddOneOutRounds(
      count: gameSettings.questionsPerSession,
    );
    _index = 0;
    _round = _rounds.isEmpty
        ? null
        : RoundResolution(
            recorder: _recorder,
            correctOptionId: _tileId(_rounds.first.oddIndex),
          );
    _advancing = false;
    _leaving = false;
    _finished = false;
    _saving = false;
    _saveSucceeded = false;
  }

  String _tileId(int index) => 'tile-$index';

  void _choose(int index) {
    final RoundResolution? round = _round;
    if (round == null || !round.acceptsChoice) {
      return;
    }
    round.choose(_tileId(index));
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
          correctOptionId: _tileId(_rounds[_index].oddIndex),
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
    final RoundFeedback? feedback = _round?.value;

    if (_rounds.isEmpty) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.oddOneOut),
        onLeave: _goHome,
        child: GameEmptyPanel(onHome: _goHome),
      );
    }
    if (_finished) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.oddOneOut),
        onLeave: _goHome,
        child: GameCompletionPanel(
          onHome: _goHome,
          onPlayAgain: () => setState(_start),
        ),
      );
    }

    final OddOneOutRound round = _rounds[_index];
    return GamePageScaffold(
      title: gameTitle(context.l10n, GameType.oddOneOut),
      onLeave: _leave,
      progressLabel: context.l10n.questionProgress(_index + 1, _rounds.length),
      instruction: context.l10n.instructionOddOneOut,
      onReplayInstruction: () =>
          replayGameInstruction(context, ref, context.l10n.instructionOddOneOut),
      showHint: _round?.showHint ?? false,
      onHint: _hint,
      child: GameRoundGlow(
        active: feedback?.message == FeedbackMessage.wellDone,
        color: AppColors.warning500,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _OddGrid(
              round: round,
              feedback: feedback,
              onChoose: _choose,
            ),
            if (feedback != null &&
                feedback.message != FeedbackMessage.none) ...<Widget>[
              const SizedBox(height: AppMetrics.s6),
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
}

class _OddGrid extends StatelessWidget {
  const _OddGrid({
    required this.round,
    required this.feedback,
    required this.onChoose,
  });

  final OddOneOutRound round;
  final RoundFeedback? feedback;
  final void Function(int index) onChoose;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth >= 600 ? 4 : 2;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          mainAxisSpacing: AppMetrics.s4,
          crossAxisSpacing: AppMetrics.s4,
          childAspectRatio: 1,
          children: <Widget>[
            for (int index = 0; index < 4; index++)
              GameStagger(
                index: index,
                child: _OddTile(
                  tileKey: Key('odd-one-out-tile-$index'),
                  index: index,
                  round: round,
                  feedback: feedback,
                  onTap: () => onChoose(index),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OddTile extends StatelessWidget {
  const _OddTile({
    required this.tileKey,
    required this.index,
    required this.round,
    required this.feedback,
    required this.onTap,
  });

  final Key tileKey;
  final int index;
  final OddOneOutRound round;
  final RoundFeedback? feedback;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String tileId = 'tile-$index';
    final bool isOdd = index == round.oddIndex;
    final bool revealed = feedback?.isRevealed ?? false;
    final bool solved = feedback?.message == FeedbackMessage.wellDone;
    final bool highlighted = isOdd && (revealed || solved);
    final bool dimmed = !highlighted &&
        (revealed || (feedback?.disabledOptionIds.contains(tileId) ?? false));

    Widget image = ExcludeSemantics(
      child: Image.asset(
        round.object.assetPath,
        width: 116,
        height: 116,
        fit: BoxFit.contain,
        errorBuilder: imageLoadFallback,
      ),
    );
    if (isOdd) {
      image = Transform.rotate(angle: -0.2, child: image);
    }

    final String label = <String>[
      localizedObjectNameFor(context, round.object),
      context.l10n.gameOddOneOutOption(index + 1),
      if (isOdd) context.l10n.gameOddOneOutDifferent,
      if (highlighted) context.l10n.correctAnswerLabel,
    ].join('. ');

    return Semantics(
      key: tileKey,
      button: true,
      enabled: !dimmed,
      selected: highlighted,
      label: label,
      child: AnimatedOpacity(
        opacity: dimmed ? 0.5 : 1,
        duration: AppMotion.of(context, AppMotion.fast),
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          curve: AppMotion.curveOf(context, AppMotion.transition),
          constraints: const BoxConstraints(minHeight: AppMetrics.primaryTarget),
          decoration: BoxDecoration(
            color: highlighted ? AppColors.surfaceHighlight : AppColors.bgSunken,
            borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
            border: Border.all(
              color: highlighted ? AppColors.warning500 : AppColors.outlineVariant,
              width: highlighted ? 3 : 1.5,
            ),
            boxShadow: highlighted
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.warning500.withValues(alpha: 0.32),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(AppMetrics.cardRadius),
            child: InkWell(
              onTap: dimmed ? null : onTap,
              child: Center(child: image),
            ),
          ),
        ),
      ),
    );
  }
}
