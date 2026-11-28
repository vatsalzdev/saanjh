import 'dart:convert';

import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:http/http.dart' as http;

/// Local-only Gemini adapter. The key is a build-time value, never source.
class GeminiChatService implements ChatService {
  GeminiChatService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? _environmentApiKey;

  static const String connectionFallback =
      "I'm having trouble connecting right now. Please try again in a moment.";

  static const String _environmentApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
  );

  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-1.5-flash:generateContent';

  static const Duration _timeout = Duration(seconds: 20);

  final http.Client _client;
  final String _apiKey;

  void dispose() => _client.close();

  @override
  Future<String> reply(
    String message,
    ChatContext context, {
    List<ChatMessage> history = const <ChatMessage>[],
  }) async {
    if (_apiKey.isEmpty) {
      return connectionFallback;
    }

    final Uri uri = Uri.parse(
      '$_endpoint?key=${Uri.encodeQueryComponent(_apiKey)}',
    );
    final Map<String, Object> body = <String, Object>{
      'systemInstruction': <String, Object>{
        'parts': <Map<String, String>>[
          <String, String>{'text': context.systemPrompt},
        ],
      },
      'contents': <Map<String, Object>>[
        ...history.map<Map<String, Object>>(_geminiContent),
        <String, Object>{
          'role': 'user',
          'parts': <Map<String, String>>[
            <String, String>{'text': message},
          ],
        },
      ],
    };

    try {
      final http.Response response = await _client
          .post(
            uri,
            headers: <String, String>{'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      if (response.statusCode != 200) {
        return connectionFallback;
      }
      final Map<String, Object?> decoded =
          jsonDecode(response.body) as Map<String, Object?>;
      final List<Object?> candidates = decoded['candidates'] as List<Object?>? ??
          const <Object?>[];
      if (candidates.isEmpty) {
        return connectionFallback;
      }
      final Map<String, Object?> candidate =
          candidates.first as Map<String, Object?>;
      final Map<String, Object?> content =
          candidate['content'] as Map<String, Object?>;
      final List<Object?> parts = content['parts'] as List<Object?>? ??
          const <Object?>[];
      if (parts.isEmpty) {
        return connectionFallback;
      }
      final String? text = (parts.first as Map<String, Object?>)['text'] as String?;
      if (text == null || text.trim().isEmpty) {
        return connectionFallback;
      }
      return text;
    } on Object {
      return connectionFallback;
    }
  }

  Map<String, Object> _geminiContent(ChatMessage message) => <String, Object>{
    'role': message.role == ChatRole.user ? 'user' : 'model',
    'parts': <Map<String, String>>[
      <String, String>{'text': message.text},
    ],
  };
}
