# Sprint 1 — Estructura Base Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactorizar el monolito `lib/main.dart` en una arquitectura multi-pantalla con Provider, añadiendo NavigationBar con 3 tabs (Análisis / Progreso / Perfil).

**Architecture:** Provider gestiona el estado compartido (`AnalysisProvider`). Cada pantalla es un `StatelessWidget` puro que consume el provider vía `Consumer<>`. `main.dart` queda reducido a root app + `_RootNavigator` con `NavigationBar`.

**Tech Stack:** Flutter 3.x · Material3 · provider ^6.1.2 · flutter_test (widget tests)

---

## File Map

| Acción | Ruta |
|--------|------|
| Modify | `pubspec.yaml` |
| Create | `lib/models/word_attempt.dart` |
| Create | `lib/providers/analysis_provider.dart` |
| Create | `lib/widgets/vibration_monitor.dart` |
| Create | `lib/widgets/word_chip.dart` |
| Create | `lib/screens/analysis_screen.dart` |
| Create | `lib/screens/history_screen.dart` |
| Create | `lib/screens/profile_screen.dart` |
| Rewrite | `lib/main.dart` |
| Rewrite | `test/widget_test.dart` |
| Create | `test/providers/analysis_provider_test.dart` |
| Create | `test/widgets/vibration_monitor_test.dart` |
| Create | `test/widgets/word_chip_test.dart` |
| Create | `test/screens/analysis_screen_test.dart` |
| Create | `test/screens/history_screen_test.dart` |
| Create | `test/navigation_test.dart` |

---

## Task 1: Agregar dependencia Provider

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Agregar provider en pubspec.yaml**

En `pubspec.yaml`, bajo `dependencies:`, añadir la línea de `provider`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.2
```

- [ ] **Step 2: Instalar dependencia**

```bash
flutter pub get
```

Salida esperada: `Got dependencies!` (sin errores).

- [ ] **Step 3: Verificar que el proyecto sigue compilando**

```bash
flutter analyze
```

Salida esperada: `No issues found!`

- [ ] **Step 4: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "chore: add provider dependency"
```

---

## Task 2: Modelo de datos WordAttempt

**Files:**
- Create: `lib/models/word_attempt.dart`
- Create: `test/providers/analysis_provider_test.dart` (parcial, se completa en Task 3)

- [ ] **Step 1: Crear el modelo**

Crear `lib/models/word_attempt.dart`:

```dart
class WordAttempt {
  final String word;
  final int accuracy;
  final DateTime timestamp;

  const WordAttempt({
    required this.word,
    required this.accuracy,
    required this.timestamp,
  });
}
```

- [ ] **Step 2: Crear test básico del modelo**

Crear `test/providers/analysis_provider_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/models/word_attempt.dart';

void main() {
  group('WordAttempt', () {
    test('stores word and accuracy', () {
      final attempt = WordAttempt(
        word: 'Mamá',
        accuracy: 92,
        timestamp: DateTime(2026, 4, 27),
      );
      expect(attempt.word, 'Mamá');
      expect(attempt.accuracy, 92);
    });
  });
}
```

- [ ] **Step 3: Correr el test y verificar que pasa**

```bash
flutter test test/providers/analysis_provider_test.dart
```

Salida esperada: `All tests passed!`

- [ ] **Step 4: Commit**

```bash
git add lib/models/word_attempt.dart test/providers/analysis_provider_test.dart
git commit -m "feat: add WordAttempt model"
```

---

## Task 3: AnalysisProvider (extrae estado de _MainInterfaceState)

**Files:**
- Create: `lib/providers/analysis_provider.dart`
- Modify: `test/providers/analysis_provider_test.dart`

- [ ] **Step 1: Escribir los tests del provider**

Reemplazar el contenido de `test/providers/analysis_provider_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/models/word_attempt.dart';
import 'package:mi_app/providers/analysis_provider.dart';

void main() {
  group('WordAttempt', () {
    test('stores word and accuracy', () {
      final attempt = WordAttempt(
        word: 'Mamá',
        accuracy: 92,
        timestamp: DateTime(2026, 4, 27),
      );
      expect(attempt.word, 'Mamá');
      expect(attempt.accuracy, 92);
    });
  });

  group('AnalysisProvider', () {
    test('initial state is idle', () {
      final provider = AnalysisProvider();
      expect(provider.isAnalyzing, false);
      expect(provider.vibrationLevel, 0.0);
      expect(provider.detectedText, 'Esperando intento...');
      expect(provider.history.length, 2);
      provider.dispose();
    });

    test('startAnalysis sets isAnalyzing to true immediately', () {
      final provider = AnalysisProvider();
      provider.startAnalysis();
      expect(provider.isAnalyzing, true);
      provider.dispose();
    });
  });
}
```

- [ ] **Step 2: Correr los tests — deben fallar porque el provider no existe aún**

```bash
flutter test test/providers/analysis_provider_test.dart
```

Salida esperada: error de compilación `Target of URI doesn't exist: 'package:mi_app/providers/analysis_provider.dart'`.

- [ ] **Step 3: Crear el provider**

Crear `lib/providers/analysis_provider.dart`:

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/word_attempt.dart';

class AnalysisProvider extends ChangeNotifier {
  bool isAnalyzing = false;
  double vibrationLevel = 0.0;
  String detectedText = 'Esperando intento...';
  String aiFeedback = 'Mantén presionado el botón para iniciar la detección.';
  List<WordAttempt> history = [
    WordAttempt(word: 'Hola', accuracy: 85, timestamp: DateTime.now()),
    WordAttempt(word: 'Agua', accuracy: 78, timestamp: DateTime.now()),
  ];
  Timer? _timer;

  void startAnalysis() {
    if (isAnalyzing) return;
    isAnalyzing = true;
    detectedText = 'Analizando...';
    aiFeedback = 'Capturando vibración y movimiento de labios...';
    vibrationLevel = 0.0;
    notifyListeners();

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      vibrationLevel = (vibrationLevel + 0.15) % 1.0;
      notifyListeners();

      if (timer.tick >= 15) {
        timer.cancel();
        isAnalyzing = false;
        vibrationLevel = 0.92;
        detectedText = '¡MAMÁ!';
        aiFeedback = '¡Perfecto! Vibración detectada al 92%. Gesto facial correcto.';
        if (!history.any((a) => a.word == 'Mamá')) {
          history.insert(
            0,
            WordAttempt(word: 'Mamá', accuracy: 92, timestamp: DateTime.now()),
          );
        }
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
```

- [ ] **Step 4: Correr los tests — deben pasar**

```bash
flutter test test/providers/analysis_provider_test.dart
```

Salida esperada: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/providers/analysis_provider.dart test/providers/analysis_provider_test.dart
git commit -m "feat: extract AnalysisProvider with state and simulation logic"
```

---

## Task 4: Widgets reutilizables (VibrationMonitor y WordChip)

**Files:**
- Create: `lib/widgets/vibration_monitor.dart`
- Create: `lib/widgets/word_chip.dart`
- Create: `test/widgets/vibration_monitor_test.dart`
- Create: `test/widgets/word_chip_test.dart`

- [ ] **Step 1: Escribir los tests de widgets — fallarán porque los widgets no existen**

Crear `test/widgets/vibration_monitor_test.dart`:

```dart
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
```

Crear `test/widgets/word_chip_test.dart`:

```dart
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
```

- [ ] **Step 2: Correr tests — deben fallar**

```bash
flutter test test/widgets/
```

Salida esperada: error de compilación por archivos inexistentes.

- [ ] **Step 3: Crear VibrationMonitor**

Crear `lib/widgets/vibration_monitor.dart`:

```dart
import 'package:flutter/material.dart';

class VibrationMonitor extends StatelessWidget {
  final double level;

  const VibrationMonitor({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vibración del Cuello',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                '${(level * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: level,
              minHeight: 8,
              color: Colors.cyanAccent,
              backgroundColor: Colors.white10,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Crear WordChip**

Crear `lib/widgets/word_chip.dart`:

```dart
import 'package:flutter/material.dart';

class WordChip extends StatelessWidget {
  final String word;

  const WordChip({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyan),
      ),
      child: Center(
        child: Text(
          word,
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Correr tests — deben pasar**

```bash
flutter test test/widgets/
```

Salida esperada: `All tests passed!`

- [ ] **Step 6: Commit**

```bash
git add lib/widgets/ test/widgets/
git commit -m "feat: add VibrationMonitor and WordChip reusable widgets"
```

---

## Task 5: AnalysisScreen

**Files:**
- Create: `lib/screens/analysis_screen.dart`
- Create: `test/screens/analysis_screen_test.dart`

- [ ] **Step 1: Escribir el test**

Crear `test/screens/analysis_screen_test.dart`:

```dart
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
```

- [ ] **Step 2: Correr el test — debe fallar**

```bash
flutter test test/screens/analysis_screen_test.dart
```

Salida esperada: error de compilación por archivo inexistente.

- [ ] **Step 3: Crear AnalysisScreen**

Crear `lib/screens/analysis_screen.dart`:

```dart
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
```

- [ ] **Step 4: Correr tests — deben pasar**

```bash
flutter test test/screens/analysis_screen_test.dart
```

Salida esperada: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/screens/analysis_screen.dart test/screens/analysis_screen_test.dart
git commit -m "feat: add AnalysisScreen consuming AnalysisProvider"
```

---

## Task 6: HistoryScreen

**Files:**
- Create: `lib/screens/history_screen.dart`
- Create: `test/screens/history_screen_test.dart`

- [ ] **Step 1: Escribir el test**

Crear `test/screens/history_screen_test.dart`:

```dart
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
```

- [ ] **Step 2: Correr el test — debe fallar**

```bash
flutter test test/screens/history_screen_test.dart
```

Salida esperada: error de compilación por archivo inexistente.

- [ ] **Step 3: Crear HistoryScreen**

Crear `lib/screens/history_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalysisProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'PROGRESO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const Text(
                'HISTORIAL DE AVANCES',
                style: TextStyle(
                  color: Colors.cyan,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: provider.history.isEmpty
                    ? const Center(
                        child: Text(
                          'Aún no hay intentos registrados.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.separated(
                        itemCount: provider.history.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final attempt = provider.history[index];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.cyan.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  attempt.word,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.cyan.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${attempt.accuracy}%',
                                    style: const TextStyle(
                                      color: Colors.cyanAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 4: Correr tests — deben pasar**

```bash
flutter test test/screens/history_screen_test.dart
```

Salida esperada: `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add lib/screens/history_screen.dart test/screens/history_screen_test.dart
git commit -m "feat: add HistoryScreen with word attempt list"
```

---

## Task 7: ProfileScreen

**Files:**
- Create: `lib/screens/profile_screen.dart`

> ProfileScreen no consume estado compartido; es estática en esta versión del MVP.

- [ ] **Step 1: Crear ProfileScreen**

Crear `lib/screens/profile_screen.dart`:

```dart
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'PERFIL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const Text(
            'CONFIGURACIÓN',
            style: TextStyle(
              color: Colors.cyan,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 30),
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.cyan.withOpacity(0.2),
                border: Border.all(color: Colors.cyan, width: 2),
              ),
              child: const Icon(Icons.person, size: 60, color: Colors.cyanAccent),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Paciente',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 30),
          const _SettingsTile(
            icon: Icons.notifications_outlined,
            label: 'Notificaciones',
            value: 'Activadas',
          ),
          const SizedBox(height: 12),
          const _SettingsTile(
            icon: Icons.language,
            label: 'Idioma',
            value: 'Español',
          ),
          const SizedBox(height: 12),
          const _SettingsTile(
            icon: Icons.bluetooth_outlined,
            label: 'Wearable',
            value: 'No conectado',
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Correr flutter analyze para verificar sin errores**

```bash
flutter analyze
```

Salida esperada: `No issues found!`

- [ ] **Step 3: Commit**

```bash
git add lib/screens/profile_screen.dart
git commit -m "feat: add ProfileScreen with static settings tiles"
```

---

## Task 8: Refactorizar main.dart + NavigationBar

**Files:**
- Rewrite: `lib/main.dart`
- Rewrite: `test/widget_test.dart`
- Create: `test/navigation_test.dart`

- [ ] **Step 1: Escribir test de navegación**

Crear `test/navigation_test.dart`:

```dart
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
```

- [ ] **Step 2: Correr test — debe fallar porque main.dart aún no tiene NavigationBar**

```bash
flutter test test/navigation_test.dart
```

Salida esperada: error (MatrixVoiceApp no tiene NavigationBar ni las pantallas nuevas).

- [ ] **Step 3: Reescribir main.dart**

Reemplazar todo el contenido de `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/analysis_provider.dart';
import 'screens/analysis_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AnalysisProvider(),
      child: const MatrixVoiceApp(),
    ),
  );
}

class MatrixVoiceApp extends StatelessWidget {
  const MatrixVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voz Matrix',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00E5FF),
          brightness: Brightness.dark,
        ),
      ),
      home: const _RootNavigator(),
    );
  }
}

class _RootNavigator extends StatefulWidget {
  const _RootNavigator();

  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}

class _RootNavigatorState extends State<_RootNavigator> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    AnalysisScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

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
        child: SafeArea(child: _screens[_currentIndex]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        backgroundColor: const Color(0xFF0F2027),
        indicatorColor: Colors.cyan.withOpacity(0.3),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mic_outlined, color: Colors.white54),
            selectedIcon: Icon(Icons.mic, color: Colors.cyanAccent),
            label: 'Análisis',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined, color: Colors.white54),
            selectedIcon: Icon(Icons.bar_chart, color: Colors.cyanAccent),
            label: 'Progreso',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: Colors.white54),
            selectedIcon: Icon(Icons.person, color: Colors.cyanAccent),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Actualizar test/widget_test.dart (el smoke test original referenciaba MyApp)**

Reemplazar el contenido de `test/widget_test.dart`:

```dart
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
```

- [ ] **Step 5: Correr todos los tests**

```bash
flutter test
```

Salida esperada: todos los tests pasan, `All tests passed!`

- [ ] **Step 6: Correr analyze final**

```bash
flutter analyze
```

Salida esperada: `No issues found!`

- [ ] **Step 7: Commit final del sprint**

```bash
git add lib/main.dart test/widget_test.dart test/navigation_test.dart
git commit -m "feat: refactor main.dart into multi-screen app with NavigationBar (Sprint 1 complete)"
```

---

## Self-Review

**Spec coverage:**
- [x] Refactor `lib/main.dart` → separado en screens/ + providers/ + widgets/ + models/
- [x] Provider para state management
- [x] NavigationBar con 3 tabs: Análisis / Progreso / Perfil
- [x] Toda la lógica de simulación preservada y migrada a `AnalysisProvider`
- [x] Tests TDD para cada unidad creada

**Placeholder scan:** Ninguno. Cada step tiene código completo.

**Type consistency:**
- `WordAttempt` definido en Task 2, usado en Task 3 (`AnalysisProvider.history`), Task 6 (`HistoryScreen`)
- `AnalysisProvider` definido en Task 3, consumido en Tasks 5, 6, 8
- `VibrationMonitor(level: double)` definido en Task 4, usado en Task 5
- `WordChip(word: String)` definido en Task 4, usado en Task 5
- Consistente en todos los tasks ✓
