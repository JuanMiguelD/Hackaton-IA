import 'package:speech_to_text/speech_to_text.dart';

class AudioService {
  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;

  Future<bool> initialize() async {
    _initialized = await _stt.initialize(
      onError: (_) {},
      onStatus: (_) {},
    );
    return _initialized;
  }

  bool get isAvailable => _initialized;

  bool get isListening => _stt.isListening;

  Future<void> startListening({
    required Function(String words) onResult,
  }) async {
    if (!_initialized) return;
    await _stt.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          onResult(result.recognizedWords);
        }
      },
      localeId: 'es_CO',
      listenFor: const Duration(seconds: 6),
      pauseFor: const Duration(seconds: 2),
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }
}
