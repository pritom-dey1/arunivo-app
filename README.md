# Arunivo

Arunivo is a mobile healthcare platform designed to make essential health services more accessible across Bangladesh. It connects patients with verified doctors and voluntary blood donors through doctor discovery, appointment workflows, digital prescriptions, and emergency blood-request coordination.

The current prototype uses a representative Chattogram dataset for validation and is not a substitute for professional medical advice or emergency services.

## Key Features

- **Doctor discovery:** Search healthcare professionals using location and availability filters.
- **Appointment management:** Browse, schedule, and manage patient appointments.
- **Digital prescriptions:** Access post-consultation prescriptions through the mobile app.
- **Blood support:** Discover blood donors and coordinate emergency blood requests.
- **Privacy-first experiences:** Apply consent controls to sensitive patient and medical information.
- **Responsive navigation:** Use four primary tabs—Home, Doctors, Blood, and Community—with profile and appointment access through the patient dashboard.

## Project Status

Arunivo is currently in **Phase 2: Core Patient Discovery and Redesigned Home Experience**.

Implemented functionality includes:

- Animated application splash screen and patient home experience
- Redesigned dashboard with coordinated animations and custom artwork
- Doctor listing with multi-criteria filtering
- Blood support directory
- Community placeholder
- Patient profile and appointment entry points

The next planned milestone is **Phase 3: Appointment Booking Workflow and Location Architecture**.

## Technology

- Flutter and Dart
- Supabase for backend and security infrastructure
- Feature-first application architecture
- Android, iOS, web, and desktop platform scaffolding

## Getting Started

### Prerequisites

- Flutter SDK on the stable channel
- Dart SDK compatible with `^3.13.7`
- Android Studio, Xcode, or VS Code with Flutter tooling
- An Android emulator, iOS simulator, or connected device

### Installation

```bash
git clone https://github.com/pritom-dey1/arunivo-app.git
cd arunivo-app
flutter pub get
```

### Run the Application

```bash
# List available devices
flutter devices

# Run on the selected device
flutter run
```

### Development Commands

```bash
# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test

# Format Dart source files
dart format lib test
```

When `flutter run` is active:

- Press `r` for hot reload
- Press `R` for hot restart
- Press `q` to quit

## Documentation

| Document | Description |
| --- | --- |
| [Project Context](context.md) | Product background, target audience, constraints, and scope |
| [Contribution Guidelines](AGENTS.md) | Working guidelines for human and AI contributors |
| [Architecture](docs/architecture.md) | Feature-first structure and architectural conventions |
| [Product Scope](docs/scope.md) | Confirmed MVP capabilities, exclusions, and future scope |
| [Security](docs/security.md) | Supabase RLS model, private storage, and threat mitigations |
| [Development Workflow](docs/development-workflow.md) | Local setup, device management, analysis, and testing |
| [Architecture Decisions](docs/decisions.md) | Architectural decisions and unresolved questions |
| [Development Roadmap](docs/tasks.md) | Implementation phases and task tracking |
| [Blood Support Flow](docs/blood-support-flow.md) | Blood request and donor coordination flow |

## Quality

Before submitting changes, run:

```bash
flutter analyze
flutter test
```

The project aims to maintain clean analysis results and passing automated tests as part of the development workflow.

## Contributing

Contributions are welcome. Before making changes, review [AGENTS.md](AGENTS.md), [context.md](context.md), and the relevant documentation in the `docs` directory.

Please keep changes focused, follow the established architecture, and include tests for new or modified behavior.
