import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/models/word_attempt.dart';
import 'package:mi_app/providers/analysis_provider.dart';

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

  group('AnalysisProvider', () {
    test('initial state is idle', () {
      final provider = AnalysisProvider();
      expect(provider.isAnalyzing, false);
      expect(provider.vibrationLevel, 0.0);
      expect(provider.detectedText, 'Esperando intento...');
      expect(provider.history.length, 2);
      provider.dispose();
    });

    test('startAnalysis sets isAnalyzing to true immediately', () {
      final provider = AnalysisProvider();
      provider.startAnalysis();
      expect(provider.isAnalyzing, true);
      provider.dispose();
    });
  });
}
