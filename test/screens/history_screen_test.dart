import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mi_app/providers/analysis_provider.dart';
import 'package:mi_app/screens/history_screen.dart';

Widget _wrap() => ChangeNotifierProvider(
      create: (_) => AnalysisProvider(),
      child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
    );

void main() {
  testWidgets('HistoryScreen muestra entradas pre-cargadas', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text('PROGRESO'), findsOneWidget);
    expect(find.text('Hola'), findsOneWidget);
    expect(find.text('Agua'), findsOneWidget);
  });

  testWidgets('HistoryScreen muestra porcentaje de precisión', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('78%'), findsOneWidget);
  });
}
