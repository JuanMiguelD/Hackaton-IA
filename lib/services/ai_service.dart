import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AiService {
  static Map<String, dynamic> buildRequestBody({
    required String targetWord,
    required String attemptedText,
  }) {
    return {
      'contents': [
        {
          'parts': [
            {
              'text': 'Eres un terapeuta del habla que ayuda a niños con discapacidad auditiva. '
                  'El niño intentó decir: "$targetWord". '
                  'El sistema de voz detectó: "$attemptedText". '
                  'Responde en máximo 2 oraciones en español. '
                  'Indica primero qué tan cerca estuvo el intento (porcentaje 0-100%). '
                  'Luego da un consejo breve y alentador.',
            }
          ]
        }
      ],
      'generationConfig': {'maxOutputTokens': 150},
    };
  }

  Future<String> analyzeAttempt({
    required String targetWord,
    required String attemptedText,
  }) async {
    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '${ApiConfig.geminiModel}:generateContent?key=${ApiConfig.geminiApiKey}',
      );
      final response = await http.post(
        url,
        headers: {'content-type': 'application/json'},
        body: jsonEncode(buildRequestBody(
          targetWord: targetWord,
          attemptedText: attemptedText,
        )),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['candidates'][0]['content']['parts'][0]['text'] as String;
      }
      return '¡Buen intento! Sigue practicando con "$targetWord".';
    } catch (_) {
      return '¡Buen intento! Sigue practicando con "$targetWord".';
    }
  }
}
