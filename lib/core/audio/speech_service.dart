import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks game instructions aloud. Replaying an instruction is never a hint and
/// never affects metrics. Failures are surfaced so the caller can show a calm
/// message; the written instruction always remains available.
abstract interface class SpeechService {
  Future<void> speak(String text);

  Future<void> stop();
}

class FlutterTtsSpeechService implements SpeechService {
  FlutterTtsSpeechService() : _tts = FlutterTts();

  final FlutterTts _tts;

  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) {
      return;
    }
    // Indian English where available; the platform falls back gracefully.
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.42);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(true);
    _configured = true;
  }

  @override
  Future<void> speak(String text) async {
    await _configure();
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      // Stopping is best-effort: a missing engine must never block navigation.
    }
  }
}

final Provider<SpeechService> speechServiceProvider = Provider<SpeechService>((
  Ref ref,
) {
  final SpeechService service = FlutterTtsSpeechService();
  ref.onDispose(service.stop);
  return service;
});
