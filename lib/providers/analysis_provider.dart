import 'dart:async';
import 'package:flutter/material.dart';
import '../models/word_attempt.dart';
import '../services/audio_service.dart';
import '../services/ai_service.dart';

class AnalysisProvider extends ChangeNotifier {
  final AudioService _audioService;
  final AiService _aiService;

  AnalysisProvider({
    AudioService? audioService,
    AiService? aiService,
  })  : _audioService = audioService ?? AudioService(),
        _aiService = aiService ?? AiService();

  bool isAnalyzing = false;
  double vibrationLevel = 0.0;
  String detectedText = 'Esperando intento...';
  String aiFeedback = 'Mantén presionado el botón para iniciar la detección.';
  String targetWord = 'Mamá';
  List<WordAttempt> history = [
    WordAttempt(word: 'Hola', accuracy: 85, timestamp: DateTime.now()),
    WordAttempt(word: 'Agua', accuracy: 78, timestamp: DateTime.now()),
  ];
  Timer? _vibrationTimer;
  bool _resultReceived = false;

  static const _practiceWords = ['Mamá', 'Papá', 'Agua', 'Hola', 'Gracias'];
  List<String> get practiceWords => _practiceWords;

  Future<void> startAnalysis() async {
    if (isAnalyzing) return;
    _resultReceived = false;
    isAnalyzing = true;
    detectedText = 'Escuchando...';
    aiFeedback = 'Habla ahora. Intenta decir "$targetWord".';
    vibrationLevel = 0.0;
    notifyListeners();

    _vibrationTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      vibrationLevel = (vibrationLevel + 0.08) % 1.0;
      notifyListeners();
    });

    try {
      final initialized = await _audioService.initialize();
      if (!initialized) {
        await _finishAnalysis(recognizedText: '');
        return;
      }

      await _audioService.startListening(
        onResult: (words) {
          if (!_resultReceived) {
            _resultReceived = true;
            unawaited(_finishAnalysis(recognizedText: words));
          }
        },
      );

      await Future.delayed(const Duration(seconds: 7));
      if (isAnalyzing && !_resultReceived) {
        _resultReceived = true;
        await _audioService.stopListening();
        await _finishAnalysis(recognizedText: '');
      }
    } catch (_) {
      if (isAnalyzing) {
        await _finishAnalysis(recognizedText: '');
      }
    }
  }

  Future<void> _finishAnalysis({required String recognizedText}) async {
    _vibrationTimer?.cancel();

    final displayText = recognizedText.isEmpty ? '(sin audio)' : recognizedText;
    detectedText = displayText.toUpperCase();
    aiFeedback = 'Analizando con IA...';
    notifyListeners();

    final feedback = await _aiService.analyzeAttempt(
      targetWord: targetWord,
      attemptedText: recognizedText.isEmpty ? 'inaudible' : recognizedText,
    );

    final accuracy = _estimateAccuracy(targetWord, recognizedText);
    vibrationLevel = accuracy / 100.0;
    isAnalyzing = false;
    aiFeedback = feedback;

    if (recognizedText.isNotEmpty && accuracy > 30) {
      history.insert(
        0,
        WordAttempt(word: targetWord, accuracy: accuracy, timestamp: DateTime.now()),
      );
    }
    notifyListeners();
  }

  int _estimateAccuracy(String target, String recognized) {
    if (recognized.isEmpty) return 0;
    final t = target.toLowerCase();
    final r = recognized.toLowerCase();
    if (r == t) return 98;
    if (r.contains(t) || t.contains(r)) return 85;
    final targetChars = t.split('');
    int matches = 0;
    for (final c in targetChars) {
      if (r.contains(c)) matches++;
    }
    return ((matches / targetChars.length) * 100).clamp(0, 80).toInt();
  }

  void setTargetWord(String word) {
    targetWord = word;
    detectedText = 'Esperando intento...';
    aiFeedback = 'Mantén presionado el botón para decir "$word".';
    notifyListeners();
  }

  @override
  void dispose() {
    _vibrationTimer?.cancel();
    super.dispose();
  }
}
