import 'package:dementia_care/features/games/application/round_resolution.dart';
import 'package:dementia_care/features/games/application/session_recorder.dart';
import 'package:dementia_care/features/games/domain/difficulty.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/domain/round_feedback.dart';
import 'package:flutter_test/flutter_test.dart';

SessionRecorder _recorder() {
  return SessionRecorder(
    patientId: 'p1',
    gameType: GameType.memoryRecall,
    difficulty: Difficulty.easy,
  );
}

void main() {
  group('round resolution', () {
    test('the first gentle slip does not advance the round', () {
      final RoundResolution round = RoundResolution(
        recorder: _recorder(),
        correctOptionId: 'a',
      );

      expect(round.choose('b'), ChoiceResult.firstWrong);
      expect(round.resolved, isFalse);
      expect(round.showHint, isTrue);
      expect(round.recorder.totalQuestions, 0);
    });

    test('a hint resolves once, hides the hint and records assistance once', () {
      final RoundResolution round = RoundResolution(
        recorder: _recorder(),
        correctOptionId: 'a',
      );

      expect(round.useHint(), isTrue);
      expect(round.useHint(), isFalse);
      expect(round.resolved, isTrue);
      expect(round.showHint, isFalse);
      expect(round.value.message, FeedbackMessage.hereItIs);
      expect(round.recorder.totalQuestions, 1);
      expect(round.recorder.hintsUsed, 1);
      expect(round.recorder.firstAttemptCorrect, 0);

      // Confirming the highlighted answer changes the message, not the metrics.
      expect(round.choose('a'), ChoiceResult.correctAssisted);
      expect(round.recorder.totalQuestions, 1);
      expect(round.recorder.hintsUsed, 1);
      expect(round.value.message, FeedbackMessage.wellDone);
    });

    test('a second slip reveals and records the answer exactly once', () {
      final RoundResolution round = RoundResolution(
        recorder: _recorder(),
        correctOptionId: 'a',
      );

      expect(round.choose('b'), ChoiceResult.firstWrong);
      expect(round.choose('c'), ChoiceResult.revealedWrong);
      expect(round.resolved, isTrue);
      expect(round.showHint, isFalse);
      expect(round.choose('c'), ChoiceResult.ignored);
      expect(round.recorder.totalQuestions, 1);
      expect(round.recorder.incorrectAttempts, 2);
      expect(round.recorder.hintsUsed, 1);
    });

    test('a correct first choice closes the round to further taps', () {
      final RoundResolution round = RoundResolution(
        recorder: _recorder(),
        correctOptionId: 'a',
      );

      expect(round.choose('a'), ChoiceResult.correctFirstTry);
      expect(round.resolved, isTrue);
      expect(round.acceptsChoice, isFalse);
      expect(round.recorder.totalQuestions, 1);
      expect(round.recorder.firstAttemptCorrect, 1);
    });
  });
}
