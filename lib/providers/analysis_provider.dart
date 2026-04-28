import 'dart:async';
import 'package:flutter/material.dart';
import '../models/word_attempt.dart';

class AnalysisProvider extends ChangeNotifier {
  bool isAnalyzing = false;
  double vibrationLevel = 0.0;
  String detectedText = 'Esperando intento...';
  String aiFeedback = 'Mantén presionado el botón para iniciar la detección.';
  List<WordAttempt> history = [
    WordAttempt(word: 'Hola', accuracy: 85, timestamp: DateTime.now()),
    WordAttempt(word: 'Agua', accuracy: 78, timestamp: DateTime.now()),
  ];
  Timer? _timer;

  void startAnalysis() {
    if (isAnalyzing) return;
    isAnalyzing = true;
    detectedText = 'Analizando...';
    aiFeedback = 'Capturando vibración y movimiento de labios...';
    vibrationLevel = 0.0;
    notifyListeners();

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      vibrationLevel = (vibrationLevel + 0.15) % 1.0;
      notifyListeners();

      if (timer.tick >= 15) {
        timer.cancel();
        isAnalyzing = false;
        vibrationLevel = 0.92;
        detectedText = '¡MAMÁ!';
        aiFeedback = '¡Perfecto! Vibración detectada al 92%. Gesto facial correcto.';
        if (!history.any((a) => a.word == 'Mamá')) {
          history.insert(
            0,
            WordAttempt(word: 'Mamá', accuracy: 92, timestamp: DateTime.now()),
          );
        }
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
