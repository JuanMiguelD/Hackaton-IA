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
              const SizedBox(height: 20),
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
                        Icons.face_unlock_outlined,
                        size: 80,
                        color: provider.isAnalyzing
                            ? Colors.cyanAccent
                            : Colors.white24,
                      ),
                      if (provider.isAnalyzing)
                        const CircularProgressIndicator(color: Colors.cyanAccent),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              VibrationMonitor(level: provider.vibrationLevel),
              const SizedBox(height: 15),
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
                        style: const TextStyle(
                          fontSize: 36,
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
              GestureDetector(
                onTapDown: (_) => provider.startAnalysis(),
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
