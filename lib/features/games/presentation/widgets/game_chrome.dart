import 'dart:async';

import 'package:dementia_care/core/audio/speech_service.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/l10n/object_names.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/features/games/domain/game_object.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_choice_card.dart';
import 'package:dementia_care/features/games/presentation/widgets/game_motion.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Speakers are a comfort, never a requirement. If the device has no speech
/// engine, the written instruction stays on screen and the game keeps working.
void replayGameInstruction(
  BuildContext context,
  WidgetRef ref,
  String text,
) {
  unawaited(_speakInstruction(context, ref, text));
}

Future<void> _speakInstruction(
  BuildContext context,
  WidgetRef ref,
  String text,
) async {
  try {
    await ref.read(speechServiceProvider).speak(text);
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.speechUnavailable)),
      );
    }
  }
}

/// Common, calm page frame for every game.
class GamePageScaffold extends StatelessWidget {
  const GamePageScaffold({
    super.key,
    required this.title,
    required this.onLeave,
    required this.child,
    this.progressLabel,
    this.instruction,
    this.onReplayInstruction,
    this.onHint,
    this.showHint = false,
  });

  final String title;
  final VoidCallback onLeave;
  final Widget child;
  final String? progressLabel;
  final String? instruction;
  final VoidCallback? onReplayInstruction;
  final VoidCallback? onHint;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        // Android back must follow the same confirm-and-save path as the
        // close button, so an unfinished session is never silently dropped.
        onLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const Key('game-leave'),
            onPressed: onLeave,
            tooltip: context.l10n.finishNowButton,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(title),
          actions: <Widget>[
            if (onReplayInstruction != null)
              IconButton(
                key: const Key('game-replay-instructions'),
                onPressed: onReplayInstruction,
                tooltip: context.l10n.replayInstructions,
                icon: const Icon(Icons.volume_up_outlined),
              ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (progressLabel != null) ...<Widget>[
                      Text(
                        progressLabel!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (instruction != null) ...<Widget>[
                      Text(
                        instruction!,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 18),
                    ],
                    GameEntrance(child: child),
                    if (showHint && onHint != null) ...<Widget>[
                      const SizedBox(height: 22),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          key: const Key('game-hint'),
                          onPressed: onHint,
                          icon: const Icon(Icons.lightbulb_outline_rounded),
                          label: Text(context.l10n.hintButton),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the calm feedback message and the only forward action: Next.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    super.key,
    required this.message,
    required this.onNext,
    required this.isLast,
  });

  final FeedbackMessage message;
  final VoidCallback onNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final (String text, Color color, IconData icon) = switch (message) {
      FeedbackMessage.tryAnother => (
        l10n.feedbackTryAgain,
        AppColors.blushRose,
        Icons.favorite_outline_rounded,
      ),
      FeedbackMessage.hereItIs => (
        l10n.feedbackAssisted,
        AppColors.brightLavender,
        Icons.visibility_outlined,
      ),
      FeedbackMessage.wellDone => (
        l10n.feedbackCorrect,
        AppColors.sunshineChampagne,
        Icons.check_circle_outline_rounded,
      ),
      FeedbackMessage.none => (
        l10n.feedbackPause,
        AppColors.surfaceLow,
        Icons.spa_outlined,
      ),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 28, color: AppColors.deepBerry),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(text, style: theme.textTheme.titleSmall),
                ),
              ],
            ),
            if (message == FeedbackMessage.wellDone ||
                message == FeedbackMessage.hereItIs) ...<Widget>[
              const SizedBox(height: 14),
              FilledButton(
                key: const Key('game-next'),
                onPressed: onNext,
                child: Text(
                  isLast ? l10n.finishButton : l10n.nextButton,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A quiet observation window with no visible countdown. The caregiver's
/// observation setting controls when the scene gently fades out; the person can
/// also say they are ready at any time.
class ObservationPanel extends StatefulWidget {
  const ObservationPanel({
    super.key,
    required this.objects,
    required this.seconds,
    required this.onReady,
    this.autoAdvance = true,
  });

  final List<GameObject> objects;
  final int seconds;
  final VoidCallback onReady;
  final bool autoAdvance;

  @override
  State<ObservationPanel> createState() => _ObservationPanelState();
}

class _ObservationPanelState extends State<ObservationPanel> {
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoAdvance) {
      _timer = Timer(Duration(seconds: widget.seconds), _ready);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _ready() {
    if (_done) {
      return;
    }
    _done = true;
    _timer?.cancel();
    widget.onReady();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          context.l10n.takeYourTime,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceMuted,
          ),
        ),
        const SizedBox(height: 16),
        GameChoiceGrid(
          children: <Widget>[
            for (final GameObject object in widget.objects)
              GameChoiceCard(
                label: localizedObjectNameFor(context, object),
                imageAssetPath: object.assetPath,
                onTap: () {},
                interactive: false,
                imageSize: 108,
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          key: const Key('game-ready'),
          onPressed: _ready,
          icon: const Icon(Icons.check_rounded),
          label: Text(context.l10n.readyButton),
        ),
      ],
    );
  }
}

String localizedObjectNameFor(BuildContext context, GameObject object) {
  return localizedObjectName(context.l10n, object.nameKey);
}

/// Returns true when the caregiver (or the person) chooses to finish for now.
Future<bool> confirmLeaveGame(BuildContext context) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ThemeData theme = Theme.of(dialogContext);
      return AlertDialog(
        title: Text(dialogContext.l10n.leaveGameTitle),
        content: Text(
          dialogContext.l10n.leaveGameBody,
          style: theme.textTheme.bodyMedium,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.keepPlayingButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.finishNowButton),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Shared end-of-session celebration. There is no score and no failure.
class GameCompletionPanel extends StatelessWidget {
  const GameCompletionPanel({
    super.key,
    required this.onHome,
    required this.onPlayAgain,
  });

  final VoidCallback onHome;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.sunshineChampagne,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: <Widget>[
              const Icon(
                Icons.local_florist_outlined,
                size: 48,
                color: AppColors.deepBerry,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.sessionSummaryTitle,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.sessionSummaryBody,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          key: const Key('game-home'),
          onPressed: onHome,
          icon: const Icon(Icons.home_outlined),
          label: Text(context.l10n.homeButton),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onPlayAgain,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.l10n.startPlaying),
        ),
      ],
    );
  }
}

