# Arunivo Tasks & Implementation Roadmap

> **Note**: This roadmap is a recommended proposal to guide iterative development, not an immutable commitment. Sequence and priorities may adjust based on product owner decisions and feedback.

---

## Current Status: Phase 0 (Completed)
- [x] **Task 0.1**: Inspect existing Flutter project, tooling, analyzer, and test setup.
- [x] **Task 0.2**: Establish pragmatic feature-first directory skeleton with `.gitkeep` markers.
- [x] **Task 0.3**: Create persistent documentation ([context.md](file:///home/pritom-dey/projects/arunivo_app/context.md), [AGENTS.md](file:///home/pritom-dey/projects/arunivo_app/AGENTS.md), [README.md](file:///home/pritom-dey/projects/arunivo_app/README.md)).
- [x] **Task 0.4**: Establish comprehensive architecture, scope, security, workflow, and decision logs in `docs/`.
- [x] **Task 0.5**: Verify zero regressions against Flutter analyzer and test suite.

---

## Proposed Future Phases

### Phase 1: Theme and Reusable UI Foundations
- [ ] **Task 1.1**: Define design system tokens (colors, typography, spacing, elevations) in `lib/core/theme/`.
- [ ] **Task 1.2**: Create light and dark themes using modern, accessible typography.
- [ ] **Task 1.3**: Implement reusable primitives in `lib/shared/widgets/` (primary buttons, outline buttons, text inputs, status badges, avatar chips).
- [ ] **Task 1.4**: Unit/widget test design system components.

### Phase 2: Navigation & Patient Mock-Data Shell
- [ ] **Task 2.1**: Integrate `go_router` for declarative navigation in `lib/app/router/`.
- [ ] **Task 2.2**: Build top-level scaffold (bottom navigation bar / app drawer) for the patient experience.
- [ ] **Task 2.3**: Implement mock data fixtures for initial patient home dashboard, quick action cards, and blood emergency banner.
- [ ] **Task 2.4**: Create widget tests for patient navigation flow.

### Phase 3: Doctor Discovery & Appointment UI
- [ ] **Task 3.1**: Build doctor list and search interface in `lib/features/doctors/presentation/` (search bar, filter bottom sheet for specialties, areas in Chattogram, fees).
- [ ] **Task 3.2**: Build doctor public profile screen (degrees, chamber addresses, consultation hours, fees).
- [ ] **Task 3.3**: Build appointment booking screen in `lib/features/appointments/presentation/` (date picker, slot selector, reason for visit).
- [ ] **Task 3.4**: Build patient appointment status tracking screen (pending, confirmed, completed).

### Phase 4: Doctor & Donor Workflows
- [ ] **Task 4.1**: Build doctor profile management and BMDC registration submission UI.
- [ ] **Task 4.2**: Build doctor schedule management and incoming appointment request review screens.
- [ ] **Task 4.3**: Build voluntary donor registration and availability toggle UI in `lib/features/donors/presentation/`.
- [ ] **Task 4.4**: Build emergency blood request feed and request creation form in `lib/features/blood_requests/presentation/`.

### Phase 5: Prescription UI
- [ ] **Task 5.1**: Build doctor digital prescription authoring screen in `lib/features/prescriptions/presentation/` (symptoms, clinical findings, medicine items with dosage/duration, instructions, follow-up date).
- [ ] **Task 5.2**: Implement prescription draft saving vs finalization confirmation modal.
- [ ] **Task 5.3**: Build patient finalized prescription view screen.
- [ ] **Task 5.4**: Prepare prescription amendment presentation view.

### Phase 6: Supabase Schema & Security Planning
- [ ] **Task 6.1**: Define database schemas for users, profiles, doctors, appointments, prescriptions, donors, and blood requests.
- [ ] **Task 6.2**: Write PostgreSQL Row-Level Security (RLS) policies enforcing ownership and least-privilege access.
- [ ] **Task 6.3**: Configure private storage buckets and access policies for doctor verification docs and prescription artifacts.
- [ ] **Task 6.4**: Document database migration scripts and backend repository structure.

### Phase 7: Backend Integration & Authorization Tests
- [ ] **Task 7.1**: Add `supabase_flutter` dependency and configure client initialization.
- [ ] **Task 7.2**: Connect authentication flows (sign up, sign in, password recovery, session persistence).
- [ ] **Task 7.3**: Implement feature repositories connecting mobile presentation layers to Supabase queries and realtime streams.
- [ ] **Task 7.4**: Execute automated backend integration and authorization test cases.

### Phase 8: End-to-End Testing & Pilot Readiness
- [ ] **Task 8.1**: Comprehensive end-to-end user journey tests across all three personas (patient, doctor, donor).
- [ ] **Task 8.2**: App performance profiling (startup time, frame rendering, network latency).
- [ ] **Task 8.3**: App packaging, icons, splash screens, and release configuration for Android and iOS.
- [ ] **Task 8.4**: Pilot release in Chattogram with early verified doctor cohort.
