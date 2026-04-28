import 'dart:async' show unawaited;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';
import '../widgets/vibration_monitor.dart';
import '../widgets/word_chip.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalysisProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Text(
                'VOZ MATRIX',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const Text(
                'PROTOTIPO DE ASISTENCIA',
                style: TextStyle(
                  color: Colors.cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Selector de palabra objetivo
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.practiceWords.length,
                  itemBuilder: (context, index) {
                    final word = provider.practiceWords[index];
                    final isSelected = word == provider.targetWord;
                    return GestureDetector(
                      onTap: () => provider.setTargetWord(word),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.cyanAccent : Colors.white10,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? Colors.cyanAccent : Colors.white24,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            word,
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Indicador de palabra actual
              Text(
                'PRACTICA: ${provider.targetWord.toUpperCase()}',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 10),

              // Visualización cámara / escucha
              Expanded(
                flex: 3,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: provider.isAnalyzing ? Colors.cyan : Colors.white10,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        provider.isAnalyzing
                            ? Icons.graphic_eq
                            : Icons.face_unlock_outlined,
                        size: 80,
                        color: provider.isAnalyzing
                            ? Colors.cyanAccent
                            : Colors.white24,
                      ),
                      if (provider.isAnalyzing)
                        const Positioned(
                          bottom: 16,
                          child: Text(
                            'ESCUCHANDO...',
                            style: TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),
              VibrationMonitor(level: provider.vibrationLevel),
              const SizedBox(height: 15),

              // Resultado
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        provider.detectedText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        provider.aiFeedback,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 15),
              const Text(
                'LOGROS DE HOY',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.history.length,
                  itemBuilder: (context, index) =>
                      WordChip(word: provider.history[index].word),
                ),
              ),
              const SizedBox(height: 20),

              // Botón principal
              GestureDetector(
                onTapDown: (_) => unawaited(provider.startAnalysis()),
                child: Container(
                  height: 70,
                  decoration: BoxDecoration(
                    color: provider.isAnalyzing ? Colors.grey : Colors.cyanAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      provider.isAnalyzing ? 'ANALIZANDO...' : 'MANTÉN PARA HABLAR',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
