import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('errorless feedback', () {
    test('a correct first choice needs no assistance', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      expect(feedback.choose('a'), ChoiceResult.correctFirstTry);
      expect(feedback.wrongAttempts, 0);
      expect(feedback.assistanceGiven, 0);
      expect(feedback.message, FeedbackMessage.wellDone);
    });

    test('the first wrong choice only quietly disables that option', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      expect(feedback.choose('b'), ChoiceResult.firstWrong);
      expect(feedback.disabledOptionIds, <String>{'b'});
      expect(feedback.isRevealed, isFalse);
      expect(feedback.assistanceGiven, 0);
      expect(feedback.message, FeedbackMessage.tryAnother);
    });

    test('a second wrong choice reveals the answer and records assistance', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      feedback.choose('b');
      expect(feedback.choose('c'), ChoiceResult.revealedWrong);
      expect(feedback.isRevealed, isTrue);
      expect(feedback.assistanceGiven, 1);
      expect(feedback.wrongAttempts, 2);
    });

    test('choosing the highlighted answer after help is assisted, not wrong', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      feedback.useHint();
      expect(feedback.choose('a'), ChoiceResult.correctAssisted);
      expect(feedback.assistanceGiven, 1);
    });

    test('a hint is counted once, even when tapped again', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      expect(feedback.useHint(), isTrue);
      expect(feedback.useHint(), isFalse);
      expect(feedback.useHint(), isFalse);
      expect(feedback.assistanceGiven, 1);
    });

    test('a disabled option is ignored and cannot advance the round', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      feedback.choose('b');
      expect(feedback.choose('b'), ChoiceResult.ignored);
      expect(feedback.wrongAttempts, 1);
    });

    test('wrong choices after the reveal do not change the record', () {
      final RoundFeedback feedback = RoundFeedback(correctOptionId: 'a');
      feedback.useHint();
      expect(feedback.choose('b'), ChoiceResult.ignored);
      expect(feedback.wrongAttempts, 0);
      expect(feedback.assistanceGiven, 1);
    });
  });
}
