# Arunivo Development Workflow

This document outlines the standard commands, quality gates, and local development practices for Arunivo.

---

## 1. Environment & Device Setup

### List Available Devices
Do not hardcode a specific device identifier into build scripts or documentation. Query the current environment dynamically:
```bash
flutter devices
```
This lists all available Android emulators, iOS simulators, physical connected hardware, and desktop/web targets.

### Launching an Emulator
If an Android virtual device is configured:
```bash
flutter emulators
flutter emulators --launch <emulator_id>
```

---

## 2. Running the Application

### Starting a Development Run
To run the application on the default or only connected target:
```bash
flutter run
```
To run on a specific target discovered from `flutter devices`:
```bash
flutter run -d <device_id>
```

### Interactive Hot Reload & Hot Restart
When launched via an active terminal session, Flutter supports interactive terminal shortcuts:
- `r`: **Hot Reload** — updates UI changes in sub-seconds while preserving widget state.
- `R`: **Hot Restart** — re-initializes application state and runs `main()` anew.
- `v`: Opens the Flutter DevTools browser inspector.
- `q`: Detaches from or terminates the application run session.

> **Important**: IDE output windows and startup logs are often background task outputs, not interactive terminal sessions. Interactive Hot Reload (`r`/`R`) functions only within an active interactive shell running `flutter run`.

---

## 3. Code Quality Gates & Verification

Before submitting any code changes, all of the following commands must be executed locally:

### 1. Code Formatting
Format all Dart files according to the standard Dart style guide:
```bash
dart format --output=none --set-exit-if-changed .
```
To apply formatting in-place:
```bash
dart format .
```

### 2. Static Analysis
Run the static analyzer to detect lint violations, type mismatches, or deprecated APIs:
```bash
flutter analyze
```
All commits and pull requests must pass with **0 warnings and 0 errors**.

### 3. Automated Test Suite
Execute the test suite to verify smoke tests, unit tests, and widget tests:
```bash
flutter test
```
To run a specific test file:
```bash
flutter test test/widget_test.dart
```

---

## 4. Dependency Management
- **No Unjustified Dependencies**: Do not add packages to `pubspec.yaml` without explicit requirement approval.
- **Resolving Dependencies**: When dependencies are modified:
  ```bash
  flutter pub get
  ```
- **Checking for Outdated Packages**:
  ```bash
  flutter pub outdated
  ```
- **Preserve Platform Constraints**: Do not modify native Android Gradle, iOS Podfile, or Flutter SDK constraints without verified technical requirements.
