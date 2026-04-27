import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const MatrixVoiceApp());
}

class MatrixVoiceApp extends StatelessWidget {
  const MatrixVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voz Matrix Prototipo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const MainInterface(),
    );
  }
}

class MainInterface extends StatefulWidget {
  const MainInterface({super.key});

  @override
  State<MainInterface> createState() => _MainInterfaceState();
}

class _MainInterfaceState extends State<MainInterface> {
  bool isAnalyzing = false;
  double vibrationLevel = 0.0;
  String detectedText = "Esperando intento...";
  String aiFeedback = "Mantén presionado el botón para iniciar la detección.";
  List<String> history = ["Hola", "Agua"];
  Timer? _timer;

  void _startAnalysis() {
    setState(() {
      isAnalyzing = true;
      detectedText = "Analizando...";
      aiFeedback = "Capturando vibración y movimiento de labios...";
      vibrationLevel = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        vibrationLevel = (vibrationLevel + 0.15) % 1.0;
      });

      if (timer.tick >= 15) {
        timer.cancel();
        setState(() {
          isAnalyzing = false;
          vibrationLevel = 0.92;
          detectedText = "¡MAMÁ!";
          aiFeedback = "¡Perfecto! Vibración detectada al 92%. Gesto facial correcto.";
          if (!history.contains("Mamá")) history.insert(0, "Mamá");
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                const Text("VOZ MATRIX", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const Text("PROTOTIPO DE ASISTENCIA", style: TextStyle(color: Colors.cyan, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                // Cámara Simulada
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: isAnalyzing ? Colors.cyan : Colors.white10),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.face_unlock_outlined, size: 80, color: isAnalyzing ? Colors.cyanAccent : Colors.white24),
                        if (isAnalyzing) const CircularProgressIndicator(color: Colors.cyanAccent),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Monitor de Sensores
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Vibración del Cuello", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          Text("${(vibrationLevel * 100).toInt()}%", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(value: vibrationLevel, minHeight: 8, color: Colors.cyanAccent, backgroundColor: Colors.white10),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                // Resultados
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(detectedText, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF1A237E))),
                        const SizedBox(height: 8),
                        Text(aiFeedback, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Historial de Logros
                const Text("LOGROS DE HOY", style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: history.length,
                    itemBuilder: (context, index) => Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.cyan),
                      ),
                      child: Center(
                        child: Text(history[index], style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Botón de Acción
                GestureDetector(
                  onTapDown: (_) => _startAnalysis(),
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: isAnalyzing ? Colors.grey : Colors.cyanAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        isAnalyzing ? "ANALIZANDO..." : "MANTÉN PARA HABLAR",
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}