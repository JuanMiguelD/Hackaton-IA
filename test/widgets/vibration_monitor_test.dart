import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/widgets/vibration_monitor.dart';

void main() {
  testWidgets('VibrationMonitor muestra el porcentaje correcto', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: VibrationMonitor(level: 0.75)),
      ),
    );
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Vibración del Cuello'), findsOneWidget);
  });

  testWidgets('VibrationMonitor con nivel 0 muestra 0%', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: VibrationMonitor(level: 0.0)),
      ),
    );
    expect(find.text('0%'), findsOneWidget);
  });
}
