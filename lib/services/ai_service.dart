import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AiService {
  static Map<String, dynamic> buildRequestBody({
    required String targetWord,
    required String attemptedText,
  }) {
    return {
      'model': ApiConfig.claudeModel,
      'max_tokens': 150,
      'messages': [
        {
          'role': 'user',
          'content': 'Eres un terapeuta del habla que ayuda a niños con discapacidad auditiva. '
              'El niño intentó decir: "$targetWord". '
              'El sistema de voz detectó: "$attemptedText". '
              'Responde en máximo 2 oraciones en español. '
              'Indica primero qué tan cerca estuvo el intento (porcentaje 0-100%). '
              'Luego da un consejo breve y alentador.',
        }
      ],
    };
  }

  Future<String> analyzeAttempt({
    required String targetWord,
    required String attemptedText,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'x-api-key': ApiConfig.claudeApiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
        body: jsonEncode(buildRequestBody(
          targetWord: targetWord,
          attemptedText: attemptedText,
        )),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['content'] as List<dynamic>;
        return (content[0] as Map<String, dynamic>)['text'] as String;
      }
      return '¡Buen intento! Sigue practicando con "$targetWord".';
    } catch (_) {
      return '¡Buen intento! Sigue practicando con "$targetWord".';
    }
  }
}
