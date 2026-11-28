import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/data/models/game_session.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/caregiver_ai/application/gemini_chat_service.dart';
import 'package:dementia_care/features/patient/application/daily_mood.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String caregiverAiPath = '/caregiver-ai';

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({required this.role, required this.text});

  final ChatRole role;
  final String text;
}

/// Activity-only context. The patient's name never enters this object.
class ChatContext {
  const ChatContext({
    required this.age,
    required this.gender,
    required this.gamesPlayed,
    required this.averageAccuracyPercent,
    required this.mood,
  });

  final int? age;
  final String? gender;
  final int gamesPlayed;
  final int averageAccuracyPercent;
  final String? mood;

  String get systemPrompt {
    final StringBuffer buffer = StringBuffer()
      ..writeln('You are a compassionate dementia care assistant.')
      ..writeln('Never diagnose. Never give medical advice.')
      ..writeln(
        'Use only anonymized activity context and speak about the patient, '
        'never using the patient’s name.',
      )
      ..writeln('Keep suggestions warm, practical and brief.')
      ..writeln('Here is the context (last 7 days):')
      ..writeln('- Person: the patient')
      ..writeln('- Age: ${age ?? 'not shared'}')
      ..writeln('- Gender: ${gender ?? 'not shared'}')
      ..writeln('- Games played: $gamesPlayed')
      ..writeln('- Average first-response accuracy: $averageAccuracyPercent%')
      ..writeln('- Today’s mood: ${mood ?? 'not recorded'}');
    return buffer.toString();
  }
}

final FutureProvider<ChatContext> chatContextProvider =
    FutureProvider<ChatContext>((Ref ref) async {
      final DateTime now = DateTime.now();
      final UserProfile? profile = await ref
          .read(profileRepositoryProvider)
          .getProfile();
      final String? patientId =
          ref.read(sessionControllerProvider).patientId;
      final List<GameSession> sessions = patientId == null
          ? const <GameSession>[]
          : await ref.read(sessionRepositoryProvider).getSessionsForPatient(
            patientId,
            from: now.subtract(const Duration(days: 7)),
            to: now,
          );
      final double accuracy = sessions.isEmpty
          ? 0
          : sessions.fold<double>(
                 0,
                (double sum, GameSession session) =>
                    sum + session.responseAccuracy,
              ) /
              sessions.length;
      final String? mood = ref
          .read(dailyMoodServiceProvider)
          .moodFor(now)
          ?.name;

      return ChatContext(
        age: profile?.age,
        gender: profile?.gender.id,
        gamesPlayed: sessions.length,
        averageAccuracyPercent: (accuracy * 100).round(),
        mood: mood,
      );
    });

abstract interface class ChatService {
  Future<String> reply(
    String message,
    ChatContext context, {
    List<ChatMessage> history = const <ChatMessage>[],
  });
}

/// Local-only stand-in for a future assistant. No HTTP, no account, no upload.
class MockChatService implements ChatService {
  const MockChatService({
    this.delay = const Duration(milliseconds: 1500),
  });

  final Duration delay;

  @override
  Future<String> reply(
    String message,
    ChatContext context, {
    List<ChatMessage> history = const <ChatMessage>[],
  }) async {
    await Future<void>.delayed(delay);
    final String moodLine = context.mood == null
        ? 'No mood was recorded today.'
        : 'Today’s check-in was ${context.mood}.';
    return 'Thank you for sharing. For the patient, the last seven days show '
        '${context.gamesPlayed} games with '
        '${context.averageAccuracyPercent}% average accuracy. '
        '$moodLine Keep the next step small, familiar and unhurried.';
  }
}

final Provider<ChatService> chatServiceProvider = Provider<ChatService>((Ref ref) {
  const String apiKey = String.fromEnvironment('GEMINI_API_KEY');
  if (apiKey.isEmpty) {
    return const MockChatService();
  }
  final GeminiChatService service = GeminiChatService(apiKey: apiKey);
  ref.onDispose(service.dispose);
  return service;
});

class ChatState {
  const ChatState({
    this.messages = const <ChatMessage>[],
    this.thinking = false,
  });

  final List<ChatMessage> messages;
  final bool thinking;
}

final NotifierProvider<ChatController, ChatState> chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);

class ChatController extends Notifier<ChatState> {
  static const String disclaimer =
      'I am an AI assistant. I cannot give medical diagnoses. '
      'Please consult a doctor for medical advice.';

  int _generation = 0;

  ChatState _initialState() => ChatState(
    messages: <ChatMessage>[
      const ChatMessage(role: ChatRole.assistant, text: disclaimer),
    ],
  );

  @override
  ChatState build() => _initialState();

  void clear() {
    _generation++;
    state = _initialState();
  }

  Future<void> send(String message) async {
    final String text = message.trim();
    if (text.isEmpty || state.thinking) {
      return;
    }
    final int generation = ++_generation;
    final List<ChatMessage> history = state.messages;
    state = ChatState(
      messages: <ChatMessage>[
        ...history,
        ChatMessage(role: ChatRole.user, text: text),
      ],
      thinking: true,
    );
    try {
      final ChatContext context = await ref.read(chatContextProvider.future);
      final String reply = await ref.read(chatServiceProvider).reply(
        text,
        context,
        history: history,
      );
      if (generation != _generation) {
        return;
      }
      state = ChatState(
        messages: <ChatMessage>[
          ...state.messages,
          ChatMessage(role: ChatRole.assistant, text: reply),
        ],
      );
    } on Object {
      if (generation != _generation) {
        return;
      }
      state = ChatState(
        messages: <ChatMessage>[
          ...state.messages,
          ChatMessage(
            role: ChatRole.assistant,
            text: GeminiChatService.connectionFallback,
          ),
        ],
      );
    }
  }
}
