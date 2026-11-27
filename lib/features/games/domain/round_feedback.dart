/// Shared errorless-feedback rules for all four games.
///
/// There is no wrong-answer penalty. The first slip softly disables that option.
/// A second slip, or a deliberate hint, highlights the answer and records the
/// question as assisted. A correct first choice with no hint is the only thing
/// that counts as first-attempt correct.
enum ChoiceResult {
  ignored,
  firstWrong,
  revealedWrong,
  correctFirstTry,
  correctAfterRetry,
  correctAssisted,
}

enum FeedbackMessage { none, tryAnother, hereItIs, wellDone }

class RoundFeedback {
  RoundFeedback({required this.correctOptionId});

  final String correctOptionId;

  final Set<String> _disabledOptionIds = <String>{};
  bool _revealed = false;
  int _wrongAttempts = 0;
  int _assistanceGiven = 0;
  FeedbackMessage _message = FeedbackMessage.none;

  Set<String> get disabledOptionIds => Set<String>.unmodifiable(_disabledOptionIds);
  bool get isRevealed => _revealed;
  int get wrongAttempts => _wrongAttempts;

  /// 1 when assistance was given (hint or second wrong), otherwise 0.
  int get assistanceGiven => _assistanceGiven;
  FeedbackMessage get message => _message;

  bool get isResolved => _revealed;

  ChoiceResult choose(String optionId) {
    if (_disabledOptionIds.contains(optionId)) {
      return ChoiceResult.ignored;
    }
    if (optionId == correctOptionId) {
      if (_revealed) {
        _message = FeedbackMessage.wellDone;
        return ChoiceResult.correctAssisted;
      }
      if (_wrongAttempts == 0) {
        _message = FeedbackMessage.wellDone;
        return ChoiceResult.correctFirstTry;
      }
      _message = FeedbackMessage.wellDone;
      return ChoiceResult.correctAfterRetry;
    }

    // A wrong choice after the answer is shown is simply ignored: no more
    // corrections, no new signal.
    if (_revealed) {
      return ChoiceResult.ignored;
    }

    _wrongAttempts += 1;
    if (_wrongAttempts == 1) {
      _disabledOptionIds.add(optionId);
      _message = FeedbackMessage.tryAnother;
      return ChoiceResult.firstWrong;
    }

    _reveal();
    return ChoiceResult.revealedWrong;
  }

  /// Highlights the correct answer. Returns true only the first time, so a
  /// question can never be counted as assisted twice.
  bool useHint() {
    if (_revealed) {
      return false;
    }
    _reveal();
    return true;
  }

  void _reveal() {
    _revealed = true;
    if (_assistanceGiven == 0) {
      _assistanceGiven = 1;
    }
    _message = FeedbackMessage.hereItIs;
  }
}
