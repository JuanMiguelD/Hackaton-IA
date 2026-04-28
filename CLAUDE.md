# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Voz Matrix** — Flutter app for children with hearing disabilities learning to speak. Uses AI to analyze vibrations, facial gestures, and sound to interpret pronunciation attempts, gives real-time feedback on proximity to correct phonemes/words, and translates attempts into text/audio. Also tracks learning progress for parents and tutors.

**Target users:** Children with hearing disabilities (primary), plus families, caregivers, and educators.

**Hardware vision (Mark 2 wearable — reference `Prototipo visisual.jpeg`):**
- Ergonomic collar with contact laryngophone (multipoint gel-contact mic array)
- Haptic feedback matrix on the neck (directional vibrations as acoustic coaching)
- Pulmonary tension sensor patches on chest and back
- Control + battery module (USB-C, LED status)
- Companion mobile app with camera for lip-reading

**"Efecto WOW" (3-step pitch):**
1. Sensor (chest/neck) + mic + camera capture vibrations, sound, and facial gestures
2. AI identifies what the child is attempting to say and how close the pronunciation is
3. App gives real-time improvement guidance and translates the attempt into text/audio

**Hackathon impact goal:** Improve quality of life for 10% of the deaf population in Colombia.

---

## Commands

```bash
# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run

# Run on specific platform
flutter run -d chrome     # Web
flutter run -d windows    # Windows desktop
flutter run -d android    # Android

# Analyze code
flutter analyze

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Build release APK
flutter build apk --release
```

---

## Current Architecture (single-file prototype)

All code lives in `lib/main.dart`.

- `MatrixVoiceApp` — root `StatelessWidget`, `MaterialApp` with dark cyan Material3 theme (`seedColor: 0xFF00E5FF`, `Brightness.dark`)
- `MainInterface` / `_MainInterfaceState` — sole screen; all UI and simulated logic here

### State machine in `_MainInterfaceState`
- `isAnalyzing` / `vibrationLevel` / `detectedText` / `aiFeedback` drive all UI states
- `_startAnalysis()` → `Timer.periodic` (100 ms ticks, 15 ticks) increments `vibrationLevel`, then hardcodes result `"¡MAMÁ!"` at 92%
- `history` is an in-memory list of recognized words (horizontal chip list)

### Design language
- Background: dark gradient `0xFF0F2027 → 0xFF203A43 → 0xFF2C5364`
- Accent: `Colors.cyanAccent` / `Color(0xFF00E5FF)` for active/detected states
- Result card: white background, dark-blue text `0xFF1A237E`
- UX pattern: `GestureDetector.onTapDown` → hold-to-speak

---

## MVP Target Architecture (planned)

```
lib/
  main.dart                  # App root + routing only
  screens/
    analysis_screen.dart     # Main hold-to-speak + real-time feedback
    history_screen.dart      # Progress log with sessions and words
    profile_screen.dart      # Child profile + settings
  services/
    audio_service.dart       # Mic capture (record / flutter_sound)
    ai_service.dart          # Claude API — phoneme analysis & feedback
    storage_service.dart     # SharedPreferences / sqflite persistence
  widgets/
    vibration_monitor.dart   # Reusable sensor-level progress bar
    word_chip.dart           # Achievement chip
```

**State management:** Provider (lightest lift for hackathon scope).

---

## Dependencies

Current: Flutter SDK + `cupertino_icons` only. SDK constraint `^3.11.5`.

Planned for MVP:
| Package | Purpose |
|---|---|
| `record` | Microphone capture |
| `camera` | Camera preview (lip-reading placeholder) |
| `provider` | State management |
| `shared_preferences` | Persist history/profile |
| `http` or `dart_anthropic` | Claude API calls |
| `permission_handler` | Runtime mic + camera permissions |
| `flutter_tts` | Text-to-speech output |

---

## Key Architectural Decisions

- **No real sensor integration yet.** The wearable (BLE, vibration sensors, laryngophone) is a future hardware milestone; MVP simulates it or uses phone mic/camera only.
- **AI via API, not on-device model.** Training a custom model is the hardest technical challenge (per hackathon context). MVP delegates to Claude API for phoneme/word recognition and feedback generation.
- **Spanish-first.** All UI strings are in Spanish. Keep it that way.

---

## Installed Skills for This Project

| Skill | Purpose |
|---|---|
| `ui-ux-pro-max:ui-ux-pro-max` | UI/UX design guidance (already installed, 11K+ installs) |
| `mindrally/skills@flutter` | Flutter best practices (288 installs — install if needed) |
| `slavingia/skills@mvp` | MVP scoping and prioritization (407 installs — install if needed) |
| `superpowers:writing-plans` | Multi-step implementation planning |
| `superpowers:brainstorming` | Feature ideation before building |
