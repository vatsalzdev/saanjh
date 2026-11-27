import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';

/// The single source of truth for one playable round.
///
/// A round is resolved when the answer is revealed (by a hint or a second
/// gentle slip) or when the correct option is chosen. Resolution records the
/// question exactly once and is what enables Next/Finish. Keeping this rule in
/// one place stops the feedback panel and the game state from disagreeing.
class RoundResolution {
  RoundResolution({
    required this.recorder,
    required this.correctOptionId,
  }) : feedback = RoundFeedback(correctOptionId: correctOptionId);

  final SessionRecorder recorder;
  final String correctOptionId;
  final RoundFeedback feedback;

  bool _recorded = false;

  RoundFeedback get value => feedback;

  /// True once the round may advance.
  bool get resolved => _recorded;

  /// True while the highlighted answer may still be tapped to confirm it.
  bool get acceptsChoice => !_recorded || feedback.isRevealed;

  bool get showHint => !_recorded;

  ChoiceResult choose(String optionId) {
    final ChoiceResult result = feedback.choose(optionId);
    if (_isCorrect(result) || feedback.isRevealed) {
      _recordOnce();
    }
    return result;
  }

  bool useHint() {
    if (!feedback.useHint()) {
      return false;
    }
    _recordOnce();
    return true;
  }

  void _recordOnce() {
    if (_recorded) {
      return;
    }
    _recorded = true;
    recorder.recordQuestion(
      wrongAttempts: feedback.wrongAttempts,
      assistanceGiven: feedback.assistanceGiven > 0,
    );
  }

  static bool _isCorrect(ChoiceResult result) {
    return result == ChoiceResult.correctFirstTry ||
        result == ChoiceResult.correctAfterRetry ||
        result == ChoiceResult.correctAssisted;
  }
}
