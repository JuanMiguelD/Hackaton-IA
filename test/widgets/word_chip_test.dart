import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/widgets/word_chip.dart';

void main() {
  testWidgets('WordChip muestra la palabra recibida', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: WordChip(word: 'Mamá')),
      ),
    );
    expect(find.text('Mamá'), findsOneWidget);
  });
}
