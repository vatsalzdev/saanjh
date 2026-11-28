import 'dart:convert';

import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:dementia_care/features/caregiver_ai/application/gemini_chat_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const ChatContext _context = ChatContext(
  age: 79,
  gender: 'female',
  gamesPlayed: 4,
  averageAccuracyPercent: 75,
  mood: 'okay',
);

void main() {
  test('posts anonymized history and parses the Gemini reply', () async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, Object>{
          'candidates': <Object>[
            <String, Object>{
              'content': <String, Object>{
                'parts': <Object>[
                  <String, String>{'text': 'A gentle next step for the patient.'},
                ],
              },
            },
          ],
        }),
        200,
        headers: <String, String>{'content-type': 'application/json'},
      );
    });
    final GeminiChatService service = GeminiChatService(
      client: client,
      apiKey: 'test-key',
    );
    addTearDown(service.dispose);

    final String reply = await service.reply(
      'How is my loved one doing this week?',
      _context,
      history: const <ChatMessage>[
        ChatMessage(
          role: ChatRole.assistant,
          text: 'I am an AI assistant. I cannot give medical diagnoses.',
        ),
      ],
    );

    expect(reply, 'A gentle next step for the patient.');
    expect(captured.method, 'POST');
    expect(captured.url.host, 'generativelanguage.googleapis.com');
    expect(
      captured.url.path,
      '/v1beta/models/gemini-1.5-flash:generateContent',
    );
    expect(captured.url.queryParameters['key'], 'test-key');

    final Map<String, Object?> body =
        jsonDecode(captured.body) as Map<String, Object?>;
    final Map<String, Object?> systemInstruction =
        body['systemInstruction']! as Map<String, Object?>;
    final List<Object?> systemParts =
        systemInstruction['parts']! as List<Object?>;
    final String systemText =
        (systemParts.first as Map<String, Object?>)['text']! as String;
    expect(systemText, contains('You are a compassionate dementia care assistant.'));
    expect(systemText, contains('Never diagnose'));
    expect(systemText, contains('Games played: 4'));
    expect(systemText, isNot(contains('Meera')));

    final List<Object?> contents = body['contents']! as List<Object?>;
    expect(contents, hasLength(2));
    expect((contents.first as Map<String, Object?>)['role'], 'model');
    expect((contents.last as Map<String, Object?>)['role'], 'user');
  });

  test('returns the gentle fallback after a server error', () async {
    final MockClient client = MockClient(
      (http.Request request) async => http.Response('server error', 500),
    );
    final GeminiChatService service = GeminiChatService(
      client: client,
      apiKey: 'test-key',
    );
    addTearDown(service.dispose);

    expect(
      await service.reply('What game should I encourage today?', _context),
      GeminiChatService.connectionFallback,
    );
  });
}
