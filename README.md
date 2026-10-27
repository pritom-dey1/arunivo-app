# Arunivo Mobile App

> **Note for AI Agents & Contributors**: Read [AGENTS.md](file:///home/pritom-dey/projects/arunivo_app/AGENTS.md) and [context.md](file:///home/pritom-dey/projects/arunivo_app/context.md) before making changes.

Arunivo is a healthcare mobile platform connecting patients, verified doctors, and voluntary blood donors nationwide across Bangladesh. The platform facilitates doctor discovery, verified appointment scheduling, post-consultation digital prescriptions, and emergency blood-request coordination with privacy-first consent controls. (Chattogram is currently supported as a representative sample dataset for prototype validation).

---

## Current Status
- **Current Phase**: Phase 2 — Core Patient Discovery UI & Redesigned Home Experience.
- **Runtime Code**: Animated splash screen, redesigned patient home with coordinated animations and custom vector artwork, patient dashboard, doctor listing with multi-criteria filters, blood support directory, and community coming-soon placeholder.
- **Navigation Structure**: 4 approved bottom navigation tabs (`Home`, `Doctors`, `Blood`, `Community`). Profile & Appointments accessible via the Patient Dashboard.
- **Quality Gates**: `flutter analyze` and `flutter test` passing with zero issues.
- **Next Planned Phase**: Phase 3 — Appointment Booking Workflow & Location Architecture.

---

## Documentation Index
Comprehensive project documentation is maintained in the repository:

- [context.md](file:///home/pritom-dey/projects/arunivo_app/context.md) — Product background, target audience, boundaries, and current constraints.
- [AGENTS.md](file:///home/pritom-dey/projects/arunivo_app/AGENTS.md) — Working guidelines for autonomous and assisted development agents.
- [docs/architecture.md](file:///home/pritom-dey/projects/arunivo_app/docs/architecture.md) — Pragmatic feature-first architectural patterns, layer responsibilities, and directory conventions.
- [docs/scope.md](file:///home/pritom-dey/projects/arunivo_app/docs/scope.md) — Confirmed MVP capabilities, planned features, and explicit exclusions.
- [docs/security.md](file:///home/pritom-dey/projects/arunivo_app/docs/security.md) — Supabase RLS security model, private document storage, and threat mitigations.
- [docs/development-workflow.md](file:///home/pritom-dey/projects/arunivo_app/docs/development-workflow.md) — Local run instructions, device management, static analysis, and testing workflows.
- [docs/decisions.md](file:///home/pritom-dey/projects/arunivo_app/docs/decisions.md) — Architectural decision records (ADRs) and unresolved product questions.
- [docs/tasks.md](file:///home/pritom-dey/projects/arunivo_app/docs/tasks.md) — Development phases and task tracking roadmap.

---

## Getting Started

### Prerequisites
- Flutter SDK (stable channel, matching Dart SDK `^3.13.7`)
- Android Studio / Xcode / VS Code configured with Flutter extensions
- Android Emulator or physical device connected

### Running Locally
```bash
# Verify attached devices or emulators
flutter devices

# Run the app on an active device
flutter run

# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test
```

### Hot Reload / Hot Restart
When running via terminal `flutter run`:
- Press `r` to trigger Hot Reload.
- Press `R` to trigger Hot Restart.
- Press `q` to quit the session.
