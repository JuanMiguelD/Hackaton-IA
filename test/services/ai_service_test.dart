import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/services/ai_service.dart';

void main() {
  group('AiService.buildRequestBody', () {
    test('tiene estructura contents/parts de Gemini', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Mamá',
        attemptedText: 'mama',
      );
      expect(body['contents'], isA<List>());
      expect(body['contents'][0]['parts'], isA<List>());
    });

    test('incluye la palabra objetivo en el mensaje', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Agua',
        attemptedText: 'agwa',
      );
      final text = body['contents'][0]['parts'][0]['text'] as String;
      expect(text.contains('Agua'), isTrue);
      expect(text.contains('agwa'), isTrue);
    });

    test('respeta maxOutputTokens 150', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Hola',
        attemptedText: 'ola',
      );
      expect(body['generationConfig']['maxOutputTokens'], 150);
    });
  });
}
