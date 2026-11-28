import 'dart:io';

import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/family_display_mode.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/games/application/game_question_builder.dart';
import 'package:dementia_care/features/games/application/round_resolution.dart';
import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/completion_status.dart';
import 'package:dementia_care/features/games/domain/game_rounds.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_chrome.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/features/profile/application/family_generator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class WhoIsThisScreen extends ConsumerWidget {
  const WhoIsThisScreen({
    super.key,
    required this.patientId,
    required this.settings,
  });

  final String patientId;
  final CareSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FamilyMember>> members = ref.watch(
      familyMembersProvider(patientId),
    );
    return members.when(
      data: (List<FamilyMember> data) => WhoIsThisGame(
        patientId: patientId,
        settings: settings,
        members: FamilyGenerator.padWithFriends(
          patientId: patientId,
          members: data,
        ),
      ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (Object error, StackTrace stackTrace) => Scaffold(
        appBar: AppBar(),
        body: GameEmptyPanel(onHome: () => context.go('/patient')),
      ),
    );
  }
}

class WhoIsThisGame extends ConsumerStatefulWidget {
  const WhoIsThisGame({
    super.key,
    required this.patientId,
    required this.settings,
    required this.members,
  });

  final String patientId;
  final CareSettings settings;
  final List<FamilyMember> members;

  @override
  ConsumerState<WhoIsThisGame> createState() => _WhoIsThisGameState();
}

class _WhoIsThisGameState extends ConsumerState<WhoIsThisGame> {
  late SessionRecorder _recorder;
  List<FamilyRound> _rounds = <FamilyRound>[];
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
    final gameSettings = widget.settings.settingsFor(GameType.whoIsThis);
    _recorder = SessionRecorder(
      patientId: widget.patientId,
      gameType: GameType.whoIsThis,
      difficulty: gameSettings.difficulty,
    );
    _rounds = GameQuestionBuilder.whoIsThis(
      members: widget.members,
      requestedMode: widget.settings.familyDisplayMode,
      difficulty: gameSettings.difficulty,
      questionCount: gameSettings.questionsPerSession,
    );
    _index = 0;
    _round = _rounds.isEmpty
        ? null
        : RoundResolution(
            recorder: _recorder,
            correctOptionId: _rounds.first.correctOptionId,
          );
    _advancing = false;
    _leaving = false;
    _finished = false;
    _saving = false;
    _saveSucceeded = false;
  }

  void _choose(FamilyOption option) {
    final RoundResolution? round = _round;
    if (round == null || !round.acceptsChoice) {
      return;
    }
    round.choose(option.id);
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
          correctOptionId: _rounds[_index].correctOptionId,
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
    if (_rounds.isEmpty) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.whoIsThis),
        onLeave: _goHome,
        child: GameEmptyPanel(
          onHome: _goHome,
          title: context.l10n.gameUnavailableTitle,
          body: context.l10n.gameUnavailableBody,
        ),
      );
    }
    if (_finished) {
      return GamePageScaffold(
        title: gameTitle(context.l10n, GameType.whoIsThis),
        onLeave: _goHome,
        child: GameCompletionPanel(
          onHome: _goHome,
          onPlayAgain: () => setState(_start),
        ),
      );
    }

    final FamilyRound currentRound = _rounds[_index];
    final RoundFeedback? feedback = _round?.value;
    final String instruction = context.l10n.instructionWhoIsThis;

    return GamePageScaffold(
      title: gameTitle(context.l10n, GameType.whoIsThis),
      onLeave: _leave,
      progressLabel: context.l10n.questionProgress(_index + 1, _rounds.length),
      instruction: instruction,
      onReplayInstruction: () =>
          replayGameInstruction(context, ref, instruction),
      showHint: _round?.showHint ?? false,
      onHint: _hint,
      child: GameRoundGlow(
        active: feedback?.message == FeedbackMessage.wellDone,
        color: AppColors.gameWho,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Semantics(
                image: true,
                label: context.l10n.familyPhotoLabel,
                child: FamilyPhoto(member: currentRound.target, size: 220),
              ),
            ),
            if (_round?.resolved ?? false) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                context.l10n.familyNameWithRelationship(
                  currentRound.target.name,
                  relationshipName(
                    context.l10n,
                    currentRound.target.relationship,
                  ),
                ),
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
            ],
            const SizedBox(height: 24),
            GameChoiceGrid(
              maxColumns: 2,
              children: <Widget>[
                for (int i = 0; i < currentRound.choices.length; i++)
                  GameStagger(
                    index: i,
                    child: _familyChoice(
                      currentRound.choices[i],
                      feedback,
                      currentRound,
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

  Widget _familyChoice(
    FamilyOption option,
    RoundFeedback? feedback,
    FamilyRound round,
  ) {
    final bool revealed = feedback?.isRevealed ?? false;
    final bool correct = feedback?.correctOptionId == option.id;
    final bool resolved = revealed || feedback?.message == FeedbackMessage.wellDone;
    final bool highlighted = correct && resolved;
    final bool disabled = resolved
        ? !correct
        : (feedback?.disabledOptionIds.contains(option.id) ?? false);
    final String label = round.mode == FamilyDisplayMode.name
        ? option.personName
        : relationshipName(context.l10n, option.relationship);
    return GameChoiceCard(
      key: Key('family-choice-${option.id}'),
      label: label,
      disabled: disabled,
      highlighted: highlighted,
      correctLabel: context.l10n.correctAnswerLabel,
      highlightColor: AppColors.gameWho,
      onTap: () => _choose(option),
    );
  }
}

class FamilyPhoto extends StatelessWidget {
  const FamilyPhoto({required this.member, required this.size, super.key});

  final FamilyMember member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String? storagePath = member.photoStoragePath;
    final String? requestedPath = GameQuestionBuilder.familyPhotoPath(member);
    Widget placeholder(BuildContext context, Object error, StackTrace? stack) =>
        const FamilyPhotoPlaceholder();

    Widget photo = const FamilyPhotoPlaceholder();
    if (requestedPath != null) {
      photo = storagePath != null
          ? Image.file(
              File(storagePath),
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: placeholder,
            )
          : Image.asset(
              requestedPath,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: placeholder,
            );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.bgSunken,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: ClipOval(child: photo),
    );
  }
}

/// Quiet silhouette used while a photo loads and whenever its file is gone.
class FamilyPhotoPlaceholder extends StatelessWidget {
  const FamilyPhotoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Icon(
        Icons.person_outline_rounded,
        size: 72,
        color: AppColors.textSecondary,
      ),
    );
  }
}
