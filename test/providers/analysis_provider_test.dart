import 'dart:async' show unawaited;
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/models/word_attempt.dart';
import 'package:mi_app/providers/analysis_provider.dart';
import 'package:mi_app/services/audio_service.dart';
import 'package:mi_app/services/ai_service.dart';

class _FakeAudioService extends AudioService {
  String? _resultToReturn;

  _FakeAudioService({String? result}) : _resultToReturn = result;

  @override
  Future<bool> initialize() async => true;

  @override
  bool get isAvailable => true;

  @override
  bool get isListening => false;

  @override
  Future<void> startListening({required Function(String words) onResult}) async {
    if (_resultToReturn != null) onResult(_resultToReturn!);
  }

  @override
  Future<void> stopListening() async {}
}

class _FakeAiService extends AiService {
  @override
  Future<String> analyzeAttempt({
    required String targetWord,
    required String attemptedText,
  }) async =>
      '¡Muy bien! 85%. Intenta abrir más la boca al decir la "a".';
}

void main() {
  group('WordAttempt', () {
    test('stores word and accuracy', () {
      final attempt = WordAttempt(
        word: 'Mamá',
        accuracy: 92,
        timestamp: DateTime(2026, 4, 27),
      );
      expect(attempt.word, 'Mamá');
      expect(attempt.accuracy, 92);
    });
  });

  group('AnalysisProvider - estado inicial', () {
    test('arranca en estado reposo', () {
      final provider = AnalysisProvider(
        audioService: _FakeAudioService(),
        aiService: _FakeAiService(),
      );
      expect(provider.isAnalyzing, false);
      expect(provider.vibrationLevel, 0.0);
      expect(provider.detectedText, 'Esperando intento...');
      expect(provider.history.length, 2);
      expect(provider.targetWord, 'Mamá');
      provider.dispose();
    });
  });

  group('AnalysisProvider - startAnalysis', () {
    test('setea isAnalyzing = true de inmediato', () {
      final provider = AnalysisProvider(
        audioService: _FakeAudioService(),
        aiService: _FakeAiService(),
      );
      unawaited(provider.startAnalysis());
      expect(provider.isAnalyzing, true);
      provider.dispose();
    });

    test('con reconocimiento exitoso agrega al historial', () async {
      final provider = AnalysisProvider(
        audioService: _FakeAudioService(result: 'mamá'),
        aiService: _FakeAiService(),
      );
      await provider.startAnalysis();
      expect(provider.isAnalyzing, false);
      expect(provider.history.any((a) => a.word == 'Mamá'), isTrue);
      provider.dispose();
    });
  });

  group('AnalysisProvider - setTargetWord', () {
    test('cambia la palabra objetivo y resetea UI', () {
      final provider = AnalysisProvider(
        audioService: _FakeAudioService(),
        aiService: _FakeAiService(),
      );
      provider.setTargetWord('Agua');
      expect(provider.targetWord, 'Agua');
      expect(provider.detectedText, 'Esperando intento...');
      provider.dispose();
    });
  });
}
