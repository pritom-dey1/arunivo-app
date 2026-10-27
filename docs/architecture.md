# Arunivo Mobile Architecture Guide

## 1. Architectural Philosophy
Arunivo adheres to a **Pragmatic Feature-First Architecture**. The design balances modularity and isolation with simplicity, preventing premature abstraction while keeping feature boundaries clean as the application expands.

Key principles:
- **Feature Encapsulation**: Code that serves a specific business capability belongs inside that feature module.
- **Minimal Core**: Cross-cutting infrastructure lives in `core/`, but features do not dump arbitrary code into core.
- **Strict Sharing Rules**: Shared widgets and helpers belong in `shared/` only when genuinely reused across multiple separate features.
- **No Monolithic Service Folders**: We do not create global "services" or "helpers" buckets where unrelated business logic accumulates.
- **Backend-Enforced Invariants**: Mobile architectural structure provides user experience and maintainability; it is **never** a substitute for backend authorization, validation, or security rules.

---

## 2. Top-Level Directory Responsibilities

```text
lib/
├── app/                  # Application bootstrap and routing orchestration
│   └── router/           # Top-level route configuration (e.g., GoRouter)
├── core/                 # Shared infrastructure, configuration, and foundational primitives
│   ├── config/           # Environment settings and app-level constants
│   ├── constants/        # Fixed domain constants (e.g., blood groups, standard paddings)
│   ├── errors/           # Exception definitions, failures, and error-handling utilities
│   ├── theme/            # Design tokens, color schemes, typography, and theme definitions
│   └── utils/            # Generic, domain-agnostic helpers (e.g., date/time formatters)
├── features/             # Business domain feature modules (see section 3)
│   ├── auth/             # User authentication, registration, password recovery
│   ├── profile/          # User and medical profile management
│   ├── doctors/          # Doctor search, filtering, and public profile view
│   ├── appointments/     # Appointment booking, slot selection, and status tracking
│   ├── prescriptions/    # Prescription drafting (doctor) and viewing (patient)
│   ├── donors/           # Blood donor registry and profile management
│   └── blood_requests/   # Blood request creation, browsing, and coordination
├── shared/               # Cross-feature reusable UI components
│   └── widgets/          # Generic custom buttons, text fields, loaders, dialogue cards
└── main.dart             # Flutter entry point
```

### Directory Details:
- **`app/`**: Holds high-level application composition. It instantiates the top-level `MaterialApp`, global providers, and the route mapping. It contains no feature-specific UI or direct database calls.
- **`core/`**: Houses modules that any feature may depend upon, but `core/` itself must **never** depend upon any module in `features/`.
- **`features/`**: The core of the application. Each feature is self-contained. Features must not reach into another feature's internal directories without an explicit public interface.
- **`shared/`**: Contains only verified multi-feature presentation primitives (e.g., `AppPrimaryButton`, `AppTextField`, `LoadingIndicator`). Avoid placing feature-specific UI here.

---

## 3. Feature Folder Conventions (For Future Implementation)

When a feature is implemented, organize it using the following layered subdirectories as needed:

```text
features/<feature_name>/
├── data/                 # Data access layer
│   ├── models/           # DTOs / JSON serialization classes
│   ├── datasources/      # Remote (Supabase client calls) and local sources
│   └── repositories/     # Repository implementations abstracting data access
├── presentation/         # Presentation layer
│   ├── screens/          # Full-screen pages (Scaffold containers)
│   ├── widgets/          # Reusable UI widgets scoped specifically to this feature
│   └── providers/        # State management controllers (e.g., Riverpod Notifiers/Providers)
└── domain/               # Optional domain layer (Only when business logic warrants it)
    ├── entities/         # Pure Dart business models
    └── usecases/         # Complex orchestration logic spanning multiple sources
```

### Guidance on Layering:
1. **Domain layer is optional**: For basic CRUD or direct data presentation, a separate domain entity and usecase layer often adds boilerplate without benefit. Introduce `domain/` only when there is complex client-side business logic, validation, or transformation.
2. **No empty folders**: Do not create placeholder folders or empty classes ahead of time. Create `data/` or `presentation/` only when actually implementing the feature.
3. **Repository boundaries**: Features communicate with the backend through repository contracts. Presentation widgets must never execute direct database queries or raw Supabase calls; they consume state through state management providers.

---

## 4. Backend & Supabase Integration Boundaries

When Supabase is integrated in future phases:
- **Single Client Provider**: A single configured `SupabaseClient` instance will be provided via `core/config/` or `core/network/`.
- **Repository Isolation**: Each feature's data layer (e.g., `DoctorsRepository`, `AppointmentsRepository`) interacts with the Supabase client to perform queries, inserts, and stream subscriptions.
- **Row-Level Security (RLS) Primacy**: Client-side filtering is for UX only. All data isolation (e.g., a patient viewing only their appointments, or doctor draft prescriptions remaining hidden) must be enforced by Postgres RLS policies in Supabase.
- **No Database Migrations in Mobile Repository**: Database schemas, SQL migrations, Edge Functions, and storage policies should be managed in a dedicated backend repository or distinct migrations directory once backend repository strategy is finalized.

---

## 5. Architectural Quality Standards
- **Keep `main.dart` Lean**: `main.dart` should only perform initial framework bindings, configure uncaught error handling, and initialize top-level providers before running `runApp()`.
- **Testability**: Features must be designed for unit and widget testing. Business logic resides in controllers/notifiers, allowing UI widgets to remain declarative and testable via `WidgetTester`.
- **Dependency Flow**:
  ```text
  features --> shared (optional)
  features --> core
  app --> features
  app --> core
  ```
  Cyclic dependencies between features or upward dependencies from `core/` are prohibited.
