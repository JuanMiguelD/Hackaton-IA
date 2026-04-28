import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mi_app/main.dart';
import 'package:mi_app/providers/analysis_provider.dart';

void main() {
  testWidgets('App arranca sin errores y muestra VOZ MATRIX', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AnalysisProvider(),
        child: const MatrixVoiceApp(),
      ),
    );
    expect(find.text('VOZ MATRIX'), findsOneWidget);
  });
}
