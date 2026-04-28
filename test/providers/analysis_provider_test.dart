import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/models/word_attempt.dart';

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
}
