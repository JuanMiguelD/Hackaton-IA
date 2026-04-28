import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mi_app/providers/analysis_provider.dart';
import 'package:mi_app/screens/analysis_screen.dart';

Widget _wrap() => ChangeNotifierProvider(
      create: (_) => AnalysisProvider(),
      child: const MaterialApp(home: Scaffold(body: AnalysisScreen())),
    );

void main() {
  testWidgets('AnalysisScreen muestra estado inicial en reposo', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text('VOZ MATRIX'), findsOneWidget);
    expect(find.text('MANTÉN PARA HABLAR'), findsOneWidget);
    expect(find.text('Esperando intento...'), findsOneWidget);
  });

  testWidgets('AnalysisScreen muestra ANALIZANDO al presionar botón', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.tap(find.text('MANTÉN PARA HABLAR'));
    await tester.pump();
    expect(find.text('ANALIZANDO...'), findsOneWidget);
  });
}
