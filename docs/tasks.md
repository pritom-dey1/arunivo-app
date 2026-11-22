# Arunivo Tasks & Implementation Roadmap

> **Note**: This roadmap is a recommended proposal to guide iterative development, not an immutable commitment. Sequence and priorities may adjust based on product owner decisions and feedback.

---

## Completed Phases

### Phase 0: Project Structure & Persistent Documentation
- [x] **Task 0.1**: Inspect existing Flutter project, tooling, analyzer, and test setup.
- [x] **Task 0.2**: Establish pragmatic feature-first directory skeleton with `.gitkeep` markers.
- [x] **Task 0.3**: Create persistent documentation ([context.md](file:///home/pritom-dey/projects/arunivo_app/context.md), [AGENTS.md](file:///home/pritom-dey/projects/arunivo_app/AGENTS.md), [README.md](file:///home/pritom-dey/projects/arunivo_app/README.md)).
- [x] **Task 0.4**: Establish comprehensive architecture, scope, security, workflow, and decision logs in `docs/`.
- [x] **Task 0.5**: Verify zero regressions against Flutter analyzer and test suite.

### Phase 1: Theme and Reusable UI Foundations
- [x] **Task 1.1**: Define design system tokens derived from the official brand logo (Royal Blue `#2668E0`, Medical Teal `#1AAB9C`, Midnight Navy `#111E2F`) in `lib/core/theme/`.
- [x] **Task 1.2**: Create Material 3 light theme with accessible typography and clean elevation/card borders.
- [x] **Task 1.3**: Implement reusable primitives in `lib/shared/widgets/` (`AppButton`, `AppCard`, `AppVerificationBadge`, `AppStatusBadge`, `AppEmptyState`, `AppSearchField`).
- [x] **Task 1.4**: Unit/widget smoke tests for design system and navigation shell.

### Phase 2: Core Patient Discovery Flow & Redesigned Home Experience
- [x] **Task 2.1**: Implement redesigned `PatientHomeScreen` from scratch with logo header, profile avatar, mobile-native hero with custom animated vector composition, search entry, specialty shortcuts, doctor preview, and voluntary blood-support highlight.
- [x] **Task 2.2**: Implement `DoctorListingScreen` with interactive search, query passing, multi-criteria filter bottom sheet (specialty, sample areas, max fee, availability), and empty state.
- [x] **Task 2.3**: Implement `DoctorProfileScreen` with credentials, visiting hours, chamber location, fee breakdown, and appointment placeholder sheet.
- [x] **Task 2.4**: Connect `MainShell` to four approved bottom navigation destinations (`Home`, `Doctors`, `Blood`, `Community` placeholder) as per ADR-06.
- [x] **Task 2.5**: Implement `PatientDashboardScreen` accessible via top header profile avatar, hosting Appointments, Prescriptions, Donor profile, and Settings.
- [x] **Task 2.6**: Complete widget test coverage in `test/features/doctors_test.dart` and `test/features/home_test.dart`.
- [x] **Task 2.7**: Replace Community placeholder with interactive health-content editorial reading experience (`CommunityFeedScreen`, `ArticleDetailScreen`, `ArticleCard`, `CommunityShareSheet`, `ReportCommentSheet`, `CommunityStateController`) under owner-approved ADR-08. Unit/widget test coverage in `test/features/community_test.dart`.
- [x] **Task 2.8**: Implement premium Patient Dashboard experience with contextual 5-destination bottom navigation bar (`Appointments`, `Prescriptions`, `Blood requests`, `Donor profile`, `Settings`) under owner-approved ADR-09. Features top-left "Return to Arunivo Home" action, default Appointments tab, state preservation via `IndexedStack`, detailed appointment and prescription preview modals, and state reuse with `BloodStateController` and `AppointmentsStateController`. Verified with 10 automated test cases in `test/features/dashboard_test.dart`.

---

## Remaining Roadmap

### Phase 3: Appointment Booking Workflow & Location Architecture
- [ ] **Task 3.1**: Slot selection UI and calendar date picker.
- [ ] **Task 3.2**: Patient reason-for-visit and appointment request confirmation.
- [ ] **Task 3.3**: Patient appointment status tracking screen (pending, confirmed, completed).
- [ ] **Task 3.4**: Dynamic Location Selection Architecture: Introduce multi-district/division data model and location selector to support nationwide search beyond initial sample fixtures.

### Phase 4: Doctor & Donor Workflows
- [ ] **Task 4.1**: Build doctor profile management and BMDC registration submission UI.
- [ ] **Task 4.2**: Build doctor schedule management and incoming appointment request review screens.
- [x] **Task 4.3**: Build voluntary donor registration and availability toggle UI in `lib/features/donors/presentation/` (`DonorOnboardingBottomSheet`, `DonorProfileSheet`, profile reuse).
- [x] **Task 4.4**: Build blood request feed, request creation form, request-specific donation offers, and vertical tracking timeline in `lib/features/blood_requests/presentation/` (`BloodSupportScreen`, `BloodRequestBottomSheet`, `DonationOfferBottomSheet`, `RequestDetailsScreen`, `DonationTrackingScreen`).
- [x] **Task 4.5**: Implement automated SMTP email notifications for blood donation coordination (`supabase/functions/blood-notification/index.ts`, `supabase/functions/_shared/mailer.ts`, `BloodStateController`):
  - **Flow A**: Branded email alert to the requester when a donor submits a blood offer (with Two-Way Handshake instructions and Anti-Scam safety notice).
  - **Flow B**: Smart-filtered urgent blood request email alert to eligible voluntary donors matching 5 criteria (exact blood group, same district, not the requester, 90-day recovery cooldown cleared, `willing_to_be_contacted == true`, and 48-hour per-donor rate limit).
- [x] **Task 4.6**: Implement real-time & push notifications for all 5 blood donation events (`offer_submitted`, `offer_accepted`, `offer_progress_updated`, `receipt_confirmed`, `urgent_request_created`) backed by `public.user_notifications` (Supabase Realtime) and `public.user_push_tokens` (FCM HTTP v1 with automatic logout token cleanup and stale token removal), plus `PushNotificationController`, foreground heads-up push banner, live unread bell badge in `HomeHeader`, and deep-routing `NotificationCenterSheet`.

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

### Phase 8: End-to-End Testing & Rollout Readiness
- [ ] **Task 8.1**: Comprehensive end-to-end user journey tests across all three personas (patient, doctor, donor).
- [ ] **Task 8.2**: App performance profiling (startup time, frame rendering, network latency).
- [ ] **Task 8.3**: App packaging, icons, splash screens, and release configuration for Android and iOS.
- [ ] **Task 8.4**: Early release testing and initial cohort rollout (incorporating supported locations such as Chattogram).
