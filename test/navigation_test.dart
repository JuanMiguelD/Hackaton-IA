import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mi_app/main.dart';
import 'package:mi_app/providers/analysis_provider.dart';

Widget _app() => ChangeNotifierProvider(
      create: (_) => AnalysisProvider(),
      child: const MatrixVoiceApp(),
    );

void main() {
  testWidgets('App arranca en pantalla de Análisis', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.text('VOZ MATRIX'), findsOneWidget);
    expect(find.text('MANTÉN PARA HABLAR'), findsOneWidget);
  });

  testWidgets('NavigationBar cambia a Progreso', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('PROGRESO'), findsOneWidget);
  });

  testWidgets('NavigationBar cambia a Perfil', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('PERFIL'), findsOneWidget);
  });
}
