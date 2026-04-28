import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/services/ai_service.dart';

void main() {
  group('AiService.buildRequestBody', () {
    test('incluye el modelo correcto', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Mamá',
        attemptedText: 'mama',
      );
      expect(body['model'], isA<String>());
      expect((body['model'] as String).contains('claude'), isTrue);
    });

    test('incluye la palabra objetivo en el mensaje', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Agua',
        attemptedText: 'agwa',
      );
      final content = body['messages'][0]['content'] as String;
      expect(content.contains('Agua'), isTrue);
      expect(content.contains('agwa'), isTrue);
    });

    test('respeta max_tokens 150', () {
      final body = AiService.buildRequestBody(
        targetWord: 'Hola',
        attemptedText: 'ola',
      );
      expect(body['max_tokens'], 150);
    });
  });
}
