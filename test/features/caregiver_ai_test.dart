import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:dementia_care/features/caregiver_ai/presentation/caregiver_chat_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

class _InstantChatService implements ChatService {
  const _InstantChatService();

  @override
  Future<String> reply(
    String message,
    ChatContext context, {
    List<ChatMessage> history = const <ChatMessage>[],
  }) async => 'A calm next step for the patient is to keep this familiar and brief.';
}

class _SlowChatService implements ChatService {
  const _SlowChatService();

  @override
  Future<String> reply(
    String message,
    ChatContext context, {
    List<ChatMessage> history = const <ChatMessage>[],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return 'A calm next step for the patient is to keep this familiar and brief.';
  }
}

Future<void> _goTo(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
  await tester.pumpAndSettle();
}

Future<void> _unlockAssistant(WidgetTester tester) async {
  await _goTo(tester, '/profile');
  await tester.ensureVisible(find.byKey(const Key('caregiver-assistant-button')));
  await tester.tap(find.byKey(const Key('caregiver-assistant-button')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('caregiver-pin-field')), '1234');
  await tester.tap(find.byKey(const Key('caregiver-pin-submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the PIN gate opens the chat only after a matching PIN', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester);
    await _goTo(tester, '/profile');

    await tester.ensureVisible(find.byKey(const Key('caregiver-assistant-button')));
    await tester.tap(find.byKey(const Key('caregiver-assistant-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('caregiver-pin-field')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('caregiver-pin-field')), '0000');
    await tester.tap(find.byKey(const Key('caregiver-pin-submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('That PIN does not match. Please check it and continue.'),
      findsOneWidget,
    );
    expect(find.byType(CaregiverChatScreen), findsNothing);

    await tester.enterText(find.byKey(const Key('caregiver-pin-field')), '1234');
    await tester.tap(find.byKey(const Key('caregiver-pin-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(CaregiverChatScreen), findsOneWidget);
  });

  testWidgets('chat renders the disclaimer, prompts and both bubble styles', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, chatServiceOverride: const _InstantChatService());
    await _unlockAssistant(tester);

    expect(
      find.text(
        'I am an AI assistant. I cannot give medical diagnoses. '
        'Please consult a doctor for medical advice.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('caregiver-prompt-0')), findsOneWidget);
    expect(find.byKey(const Key('caregiver-prompt-1')), findsOneWidget);
    expect(find.byKey(const Key('caregiver-prompt-2')), findsOneWidget);

    const String question = 'How is my loved one doing this week?';
    await tester.enterText(find.byKey(const Key('caregiver-chat-input')), question);
    await tester.tap(find.byKey(const Key('caregiver-chat-send')));
    await tester.pumpAndSettle();

    expect(find.text(question), findsOneWidget);
    expect(find.byKey(const Key('chat-bubble-user-1')), findsOneWidget);
    expect(find.byKey(const Key('chat-bubble-assistant-2')), findsOneWidget);
    expect(find.byKey(const Key('caregiver-prompt-0')), findsNothing);

    final Container userBubble = tester.widget<Container>(
      find.byKey(const Key('chat-bubble-user-1')),
    );
    final BoxDecoration userDecoration = userBubble.decoration! as BoxDecoration;
    expect(userDecoration.color, AppColors.primary);
    expect(userDecoration.borderRadius, BorderRadius.circular(20));
    expect(userDecoration.boxShadow, isNotEmpty);
    final Text userText = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('chat-bubble-user-1')),
        matching: find.byType(Text),
      ),
    );
    expect(userText.style?.color, AppColors.onPrimary);

    final Container assistantBubble = tester.widget<Container>(
      find.byKey(const Key('chat-bubble-assistant-2')),
    );
    final BoxDecoration assistantDecoration =
        assistantBubble.decoration! as BoxDecoration;
    expect(assistantDecoration.color, AppColors.surface);
    expect(assistantDecoration.borderRadius, BorderRadius.circular(20));
    final Text assistantText = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('chat-bubble-assistant-2')),
        matching: find.byType(Text),
      ),
    );
    expect(assistantText.style?.color, AppColors.ink);
  });

  testWidgets('clear chat restores the calm empty state', (WidgetTester tester) async {
    await pumpSaanjhApp(tester, chatServiceOverride: const _InstantChatService());
    await _unlockAssistant(tester);

    await tester.enterText(
      find.byKey(const Key('caregiver-chat-input')),
      'How is my loved one doing this week?',
    );
    await tester.tap(find.byKey(const Key('caregiver-chat-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat-bubble-user-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('caregiver-chat-clear')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('chat-bubble-user-1')), findsNothing);
    expect(find.byKey(const Key('chat-bubble-assistant-2')), findsNothing);
    expect(find.byKey(const Key('caregiver-prompt-0')), findsOneWidget);
    expect(
      find.text(
        'I am an AI assistant. I cannot give medical diagnoses. '
        'Please consult a doctor for medical advice.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the typing indicator fades away when the reply lands', (
    WidgetTester tester,
  ) async {
    await pumpSaanjhApp(tester, chatServiceOverride: const _SlowChatService());
    await _unlockAssistant(tester);

    await tester.enterText(
      find.byKey(const Key('caregiver-chat-input')),
      'What game should I encourage today?',
    );
    await tester.tap(find.byKey(const Key('caregiver-chat-send')));
    await tester.pump();

    expect(find.text('Thinking…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Thinking…'), findsNothing);
    expect(find.byKey(const Key('chat-bubble-assistant-2')), findsOneWidget);
  });

  test('the mock service waits and replies from anonymized context', () async {
    const ChatContext context = ChatContext(
      age: 79,
      gender: 'female',
      gamesPlayed: 4,
      averageAccuracyPercent: 75,
      mood: 'okay',
    );

    expect(context.systemPrompt, contains('You are a compassionate dementia care assistant.'));
    expect(context.systemPrompt, contains('Never diagnose'));
    expect(context.systemPrompt, contains('the patient'));
    expect(context.systemPrompt, contains('79'));
    expect(context.systemPrompt, contains('female'));
    expect(context.systemPrompt, contains('Games played: 4'));
    expect(context.systemPrompt, contains('75%'));
    expect(context.systemPrompt, isNot(contains('Meera')));

    final Stopwatch stopwatch = Stopwatch()..start();
    final String reply = await const MockChatService().reply(
      'How is my loved one doing this week?',
      context,
    );
    stopwatch.stop();

    expect(reply, contains('the patient'));
    expect(reply, contains('4 games'));
    expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(1400));
  });
}
