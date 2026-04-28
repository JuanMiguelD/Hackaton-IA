import 'dart:async' show unawaited;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mi_app/providers/analysis_provider.dart';
import 'package:mi_app/screens/analysis_screen.dart';
import 'package:mi_app/services/audio_service.dart';
import 'package:mi_app/services/ai_service.dart';

class _FakeAudioService extends AudioService {
  @override
  Future<bool> initialize() async => true;
  @override
  bool get isAvailable => true;
  @override
  bool get isListening => false;
  @override
  Future<void> startListening({required Function(String words) onResult}) async {}
  @override
  Future<void> stopListening() async {}
}

class _FakeAiService extends AiService {
  @override
  Future<String> analyzeAttempt({
    required String targetWord,
    required String attemptedText,
  }) async => '¡Muy bien! 85%.';
}

Widget _wrap() => ChangeNotifierProvider(
      create: (_) => AnalysisProvider(
        audioService: _FakeAudioService(),
        aiService: _FakeAiService(),
      ),
      child: const MaterialApp(home: Scaffold(body: AnalysisScreen())),
    );

void main() {
  testWidgets('AnalysisScreen muestra VOZ MATRIX y estado inicial', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text('VOZ MATRIX'), findsOneWidget);
    expect(find.text('MANTÉN PARA HABLAR'), findsOneWidget);
    expect(find.text('Esperando intento...'), findsOneWidget);
  });

  testWidgets('AnalysisScreen muestra palabras de práctica', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text('Mamá'), findsOneWidget);
    expect(find.text('Papá'), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
  });

  testWidgets('AnalysisScreen muestra ANALIZANDO al presionar botón', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.tap(find.text('MANTÉN PARA HABLAR'));
    await tester.pump();
    expect(find.text('ANALIZANDO...'), findsOneWidget);
  });

  testWidgets('Seleccionar palabra cambia la palabra objetivo', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.tap(find.text('Papá'));
    await tester.pump();
    expect(find.text('PRACTICA: PAPÁ'), findsOneWidget);
  });
}
