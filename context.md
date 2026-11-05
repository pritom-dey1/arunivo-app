# Arunivo Mobile App — Project Context

## 1. Product Overview
**Arunivo** is a healthcare platform connecting patients, verified doctors, and blood donors through an accessible, privacy-conscious digital experience.

- **Country**: Bangladesh
- **Target Market**: Nationwide Bangladesh (Owner-approved decision). Arunivo is strategically designed for patients, doctors, and voluntary blood donors across Bangladesh. Chattogram is one supported location used for initial prototype fixtures and sample data, not an exclusive market.
- **Current Phase**: Early MVP Development (Phase 2: Core Patient Discovery UI & Design System)
- **Product Type**: Cross-platform mobile application built with Flutter
- **Planned Backend**: Supabase (Backend-as-a-Service), planned for integration in a later phase

> **Important Operational & Scope Boundaries**:
> - The application is not a hospital, pharmacy, emergency response service, or a replacement for professional medical judgment.
> - **Nationwide Scope Clarification**: A nationwide target is a product strategy, not a claim that Arunivo is currently operating in every district or has active nationwide doctor/donor networks, verified personnel, or partnerships. Prior statements restricting the target market exclusively to Chattogram are superseded.

---

## 2. Current Development State
- **Product Foundation**: Core app shell with approved persistent navigation (`Home`, `Doctors`, `Blood`, `Community` placeholder) and top frosted header with `PatientDashboardScreen` access.
- **Doctor Discovery UI**: Specialty shortcuts, query passing, multi-criteria filter sheet, and doctor profile view.
- **Interactive & Database-Synced Blood Support**: End-to-end 5-stage blood donation coordination (`BloodSupportScreen`, `BloodRequestBottomSheet`, `DonorOnboardingBottomSheet`, `DonorProfileSheet`, `DonationOfferBottomSheet`, `RequestDetailsScreen`, `DonationTrackingScreen`, `DonationCertificateSheet`) connected to `public.donor_profiles`, `public.blood_requests`, `public.donation_offers`, and `public.donation_history` with 90-day recovery cooldown enforcement, Two-Way Handshake phone masking, Anti-Scam safety shield, and automated digital certificate issuance.
- **Tooling Verification**: `flutter analyze` and all 74 `flutter test` cases pass with zero errors.

---

## 3. Scope Status & Product Capabilities

### 3.1 Confirmed MVP Requirements
- Patient authentication, profile management, and doctor discovery.
- In-person doctor appointment scheduling and status tracking.
- Doctor verification document submission (BMDC registration).
- Doctor appointment management and post-appointment prescription generation.
- Voluntary blood donor directory with privacy controls and blood-request coordination.
- Zero pharmacy, medicine ordering, or medicine delivery features in the initial release.

### 3.2 Planned Capabilities by Persona
#### A. Patient Experience
- Account registration and sign-in.
- Profile management.
- Search and browse verified doctors across Bangladesh (with location/district filtering; Chattogram serves as an initial sample data location).
- Filter doctors by specialty, district/area, consultation fee, and availability.
- View doctor profile credentials, experience, and schedules.
- Request in-person appointments.
- Track appointment status (Pending, Confirmed, Completed, Cancelled, No-Show).
- View finalized prescriptions linked to completed appointments.
- Download prescriptions (when download/PDF export capability is implemented).
- Create and track urgent blood donation requests.

#### B. Doctor Experience
- Register and submit professional medical information.
- Submit BMDC (Bangladesh Medical and Dental Council) registration number and verification documents.
- Track profile verification status.
- Manage professional profile, chamber/hospital locations across Bangladesh, and consultation availability.
- Manage assigned appointment requests (Accept, Reschedule, Reject, Complete, Mark No-Show).
- Create, save (as draft), finalize, and amend clinical prescriptions for assigned, completed appointments.

#### C. Donor Experience
- Register as a voluntary blood donor.
- Manage blood group (A+, A-, B+, B-, AB+, AB-, O+, O-), district/area within Bangladesh, active availability status, and last donation date.
- Browse and receive relevant localized blood requests based on patient/hospital district.
- Manage phone number privacy and explicit contact-sharing consent.

#### D. Account & Role Governance
- **Dual Roles**: A person may be both a patient and a blood donor simultaneously. Roles are not mutually exclusive.
- **Privilege Escalation Protection**: Users must never be permitted to self-assign doctor verification or administrative privileges.
- **Administrative Capabilities**: Doctor credential verification, blood-request moderation, operational oversight, and audit logs. *Note: Admin mobile screens are not confirmed for the initial release; no admin UI is to be implemented on mobile now.*

### 3.3 Nationwide Scope & Location Architecture Implications
1. **Nationwide Product Strategy**: Arunivo targets all of Bangladesh, not only Chattogram. Chattogram is currently supported as a representative sample dataset for prototype validation and UI review. Any previous Chattogram-exclusive or Chattogram-only positioning is superseded.
2. **Dynamic Location Architecture**: Future location selection must support districts and divisions across all of Bangladesh. Client code must not permanently hardcode Chattogram as every user's location.
3. **Realistic Availability & Honest Empty States**: Nationwide targeting is a strategic architectural decision; it does not assume or require active doctors or donors in every district at launch. Location-specific empty states must honestly communicate when no verified doctors or active donors are currently registered in a selected area.
### 3.4 Approved Mobile Navigation & Home Architecture (Owner-Approved ADR-06, ADR-08 & ADR-09)
1. **Four-Destination Main Bottom Navigation**: Exactly four persistent bottom destinations in order:
   - **Home**: Redesigned mobile home screen featuring official logo header, accessible avatar, mobile-native hero with custom vector composition, search entry, specialty shortcuts, doctor preview, and voluntary blood-support highlight.
   - **Doctors**: Verified doctor discovery with multi-criteria filtering and BMDC credentials.
   - **Blood**: Voluntary blood donor directory and hospital blood-request coordination across Bangladesh.
   - **Community**: Editorial health-content publication experience (Owner-approved superseding previous Coming Soon placeholder). Features doctor-authored articles and Arunivo editorial guidance with search, topic filtering, like engagement, reader reflection comments, and sharing actions. Not an open or unmoderated social network; general readers do not have public post-authoring privileges.
2. **Contextual Patient Dashboard Navigation Shell (Owner-Approved ADR-09)**:
   - The top header houses the official Arunivo logo (left) and an accessible circular profile avatar (`home_profile_avatar`, right).
   - Tapping the profile avatar opens the dedicated `PatientDashboardScreen` featuring its own contextual 5-destination bottom navigation bar:
     1. **Appointments** (`Icons.calendar_today_rounded`) — Default landing tab with upcoming/past/cancelled filters, booking cards, details sheet with timeline, and "Find a doctor" empty state.
     2. **Prescriptions** (`Icons.receipt_long_rounded`) — Searchable list of finalized and amended digital prescriptions with detailed clinical preview sheet and non-clinical demo notices.
     3. **Blood requests** (`Icons.water_drop_rounded`) — Active and fulfilled blood requests created by the user, linked to the shared `BloodStateController` and existing request details flow.
     4. **Donor profile** (`Icons.volunteer_activism_rounded`) — State A (Unregistered with "Become a donor" onboarding CTA) and State B (Registered profile details, contact preference, active donation tracking link, and mandatory facility medical assessment disclaimer).
     5. **Settings** (`Icons.settings_rounded`) — Clean grouped layout covering Account, Preferences (local notification toggles, language preview), Privacy notices, Terms, About, and local demo session actions.
   - **Return to Home**: Compact Home action in the Dashboard top area (`tooltip: 'Back to Home'`, `Semantics: 'Return to Arunivo Home'`). Tapping it or system back exits the Dashboard shell, restoring `MainShell` on the Home tab with the 4 main destinations intact.
   - **Strict Boundaries**: Never renders two bottom bars at once. Reuses existing shared state singletons without data duplication. All mutation actions are explicitly local UI demonstrations with zero Supabase or external network calls.

---

## 4. Business Rules to Preserve as Planning Context
*(These are working requirements for upcoming phases, not completed backend enforcement.)*

1. **Doctor Verification**:
   - Only approved, active doctors appear in public search and doctor discovery.
   - Doctors cannot approve their own verification or change verification status.
   - Verification documents (BMDC certificates, national identity) are strictly confidential and stored in private storage.
   - All verification status changes require authorized administrative review.

2. **Appointments**:
   - Patients can only access their own authorized appointment records.
   - Doctors can only view appointments assigned to them.
   - Double-booking prevention must be enforced at the database level in Supabase.
   - Slot reservation timeouts, pending-request expiration, rejection rules, cancellation windows, and rescheduling rules require final specification.

3. **Prescriptions**:
   - Only a verified, authorized doctor can issue a prescription.
   - A prescription can only be issued for a completed appointment assigned to that specific doctor.
   - Prescription issuance is optional when clinically appropriate.
   - Draft prescriptions are private to the doctor and must never be exposed to patients.
   - Patients can only access their own finalized prescriptions.
   - Finalized prescriptions cannot be silently overwritten; corrections require an auditable versioned amendment record.
   - Administrative access to clinical prescription contents must be restricted and audited.
   - No automated medication advice, clinical validation rules, or AI diagnosis.

4. **Blood Support**:
   - Blood requests require a moderation/review workflow before broad broadcast.
   - Donor phone numbers are kept private by default. Contact disclosure requires explicit donor consent or mediated communication.
   - Arunivo does not guarantee donor response or blood availability.
   - Medical donation eligibility must not be inferred solely from the last donation date.
   - Request expiration, cancellation, and moderation policies remain open decisions.

---

## 5. Excluded Features (Strict Out of Scope)
The following features are **strictly excluded** from the current scope and must not be added without explicit written authorization:
- Pharmacy or commercial medicine ordering
- Medicine delivery logistics
- AI medical diagnosis, AI symptom checking, or AI-generated prescriptions
- Diagnostic test / lab test booking
- Health insurance integration or claims
- Public doctor ratings, open reviews, or public commentary
- Unrestricted community chat forums, open public social feeds, or general user post authoring (Community is strictly an editorial health journal published by authorized doctors and Arunivo staff)

---

## 6. Unresolved Scope Decisions
The following items are tracked as open questions, not permanently excluded and not confirmed for the initial release:
- **Online Payment**: Scope, payment gateway provider (e.g., bKash, Nagad, SSLCommerz), workflow, and timing remain unresolved.
- **Video Consultation**: Inclusion in initial MVP and third-party WebRTC/video provider remain unresolved.
- **Appointment Lifecycle Timing**: Timeouts for pending requests, late cancellation fees, and auto-expiry windows.
- **Prescription Amendment Audit**: Database schema for versioning amended prescriptions.
- **Blood Request Moderation Pipeline**: SLA and automated vs manual moderation thresholds.

---

## 7. Technology Direction

### Current Foundation:
- **Language**: Dart (SDK constraint matching Flutter installation)
- **Framework**: Flutter (cross-platform mobile)
- **Backend SDK**: `supabase_flutter` (installed & initialized via `SupabaseConfig` in `lib/core/config/supabase_config.dart`)
- **Tooling**: Standard `flutter_lints` and `flutter_test`

### Planned Future Stack (Not installed yet):
- **State Management**: `flutter_riverpod`
- **Navigation / Routing**: `go_router`
- **Localization & Formatting**: `intl`

---

## 8. Architecture Conventions
The repository follows a **Pragmatic Feature-First Architecture**:
- App composition and top-level routing in `lib/app/`.
- Cross-cutting utilities, theme, constants, network base, and error types in `lib/core/`.
- Domain/business capabilities partitioned by feature in `lib/features/`.
- Reusable UI elements in `lib/shared/widgets/` only when genuinely shared across multiple features.
- Avoid large monolithic services; avoid putting business logic inside UI widgets.
- Backend security must be independent of frontend architecture.
- **Profile Photo & Media Architecture**: Avatars uploaded from device gallery or camera are uploaded to the Supabase Storage `avatars` bucket and persisted locally in `AuthSessionStorage` (`FlutterSecureStorage`). Profile state survives app restarts and hot reloads across all headers and navigation bars.
- **Production Healthcare UX & Tone Standard**: User-facing copy must strictly reflect a real, polished healthcare service. Zero internal developer jargon, database engine names (e.g. Supabase, bucket, endpoint), or debugging terms in user-facing dialogs, snackbars, or screens.

---

## 9. Security Requirements Summary
- Supabase Row-Level Security (RLS) is mandatory for every table.
- Private Storage buckets with signed URL access for sensitive documents (BMDC verification, prescriptions).
- Zero secret keys (service-role keys) in the mobile client.
- Client-side configuration (URL, anon key) is not secret and must never be treated as an authorization mechanism.
- No sensitive personal data (PII) or credentials in logs, test mocks, or Git history.
- Legal, clinical, and data-protection compliance remains pending formal review.

---

## 10. Documentation Index
- [Architecture Guide](file:///home/pritom-dey/projects/arunivo_app/docs/architecture.md)
- [Scope & Requirements Baseline](file:///home/pritom-dey/projects/arunivo_app/docs/scope.md)
- [Security Guidelines & Threat Model](file:///home/pritom-dey/projects/arunivo_app/docs/security.md)
- [Development Workflow](file:///home/pritom-dey/projects/arunivo_app/docs/development-workflow.md)
- [Technical Decisions & Open Questions](file:///home/pritom-dey/projects/arunivo_app/docs/decisions.md)
- [Tasks & Implementation Roadmap](file:///home/pritom-dey/projects/arunivo_app/docs/tasks.md)
- [Blood Support Flow & Tracking Specification](file:///home/pritom-dey/projects/arunivo_app/docs/blood-support-flow.md)
- [End-to-End Blood Donation Workflow & Safety Architecture](file:///home/pritom-dey/projects/arunivo_app/feature_workflow/blood_donation_flow.md)
