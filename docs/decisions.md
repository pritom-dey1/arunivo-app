# Arunivo Technical Decisions & Open Questions

This document tracks approved architectural decisions (ADRs) alongside unresolved product and technical questions.

---

## 1. Approved Technical Decisions

### ADR-01: Pragmatic Feature-First Directory Structure
- **Context**: The application will grow to support multiple personas (patients, doctors, donors) with overlapping domain concerns.
- **Decision**: Adopt a feature-first folder organization (`lib/features/<feature>/`) combined with lightweight core (`lib/core/`) and app composition (`lib/app/`) roots.
- **Rationale**: Isolates features, prevents giant monolithic service files, makes feature deletion or refactoring straightforward, and minimizes merge conflicts.
- **Status**: Approved.

### ADR-02: Preserving Flutter Baseline in Initial Phase
- **Context**: Establishing initial repository structure without breaking running builds or tests.
- **Decision**: Keep the default Flutter counter implementation in [lib/main.dart](file:///home/pritom-dey/projects/arunivo_app/lib/main.dart) and [test/widget_test.dart](file:///home/pritom-dey/projects/arunivo_app/test/widget_test.dart) intact during Phase 0.
- **Rationale**: Confirms that CI, analysis, and test runners operate cleanly against a verified baseline before any application logic is written.
- **Status**: Approved.

### ADR-03: Planned State Management & Navigation Stack
- **Context**: The app will require scalable, testable state management and deep-linkable declarative routing.
- **Decision**: Plan to adopt `flutter_riverpod` for state management and `go_router` for navigation in future phases. Packages are planned but not installed until required by implementation.
- **Rationale**: Riverpod offers compile-safe, decoupled state providers without BuildContext dependency. GoRouter supports declarative routing, redirection guards, and path parameter extraction.
- **Status**: Approved Direction (Installation deferred to Phase 1 & 2).

### ADR-04: Backend Platform Selection (Supabase)
- **Context**: The product requires authentication, relational data models (PostgreSQL), real-time streams (for blood requests and appointment status), and secure file storage (BMDC docs).
- **Decision**: Adopt Supabase as the backend platform.
- **Rationale**: Built-in Row-Level Security (RLS), Postgres relational integrity, object storage, and Flutter client SDK (`supabase_flutter`).
- **Status**: Approved Direction (Backend integration deferred to Phase 6 & 7).

### ADR-05: Target Market Scope — Nationwide Bangladesh
- **Context**: Earlier drafts and planning documents described Arunivo as targeting Chattogram initially or as an exclusive pilot market.
- **Decision**: Arunivo targets all of Bangladesh nationwide as an overarching product strategy. The platform is designed to serve patients, verified doctors, and voluntary blood donors across Bangladesh. Chattogram is one supported location utilized for initial UI prototyping and sample data fixtures, not an exclusive market.
- **Rationale**: The platform's long-term utility, doctor discovery, and voluntary blood donor network are inherently national in vision. Strategic positioning must not artificially constrain future scalability or architecture to a single municipality.
- **Superseded Decisions**: Any prior statements or specifications restricting Arunivo's target market, pilot, or user base exclusively to Chattogram are formally superseded.
- **Status**: Approved (Owner-Approved Decision).
- **Architectural & Product Implications**:
  1. **Dynamic Location Selection**: Location selection mechanisms must support divisions, districts, and municipalities across all of Bangladesh.
  2. **No Hardcoded User Locations**: Future production client code and user state must not permanently hardcode Chattogram as every user's location.
  3. **Sample Data Transparency**: Chattogram sample data in current UI screens remains valid as sample data, clearly differentiated from real operational records.
  4. **Honest Empty States**: Nationwide targeting is a strategic product scope; it does not assert existing active coverage in all districts. Empty states must honestly inform users when no verified doctors or active donors are registered in a selected location.
  5. **Separate Scope Decisions**: Administrative location schema design and bilingual (Bengali/English) localization remain separate future implementation tasks. Rollout phases or operational schedules must not be fabricated.

### ADR-06: Four-Destination Bottom Navigation, Home Redesign, and Patient Dashboard
- **Context**: The bottom navigation previously featured destinations including Appointments and Profile. The Home screen required a redesigned, premium, interactive, and mobile-native visual presentation from scratch connecting patients to doctors and blood support without overwhelming clutter.
- **Decision**:
  1. Bottom navigation is streamlined to exactly four persistent destinations in order: `Home`, `Doctors`, `Blood`, `Community`.
  2. `Community` is added as an intentional, polished "Coming soon" placeholder; UI-only navigation placeholder with strictly no posts, feeds, chat, or backend.
  3. `Appointments` and `Profile` are removed from the bottom navigation bar. Their screens are preserved and accessible via the Patient Dashboard.
  4. Top header features the official Arunivo logo on the left and an accessible circular profile avatar on the right that navigates to `PatientDashboardScreen`.
  5. The Home screen is redesigned from scratch into modular sub-widgets (`HomeHeader`, `HomeHeroSection`, `HeroVectorIllustration`, `HomeSearchBar`, `HomeSpecialtiesSection`, `HomeDoctorsSection`, `HomeBloodSection`) with coordinated entrance transitions and ambient motion.
- **Rationale**: Keeps primary mobile navigation focused on core discovery and urgent healthcare needs (finding specialists and blood support) while housing account management in a standard patient dashboard.
### ADR-07: Transition to Online Video Teleconsultation & Interactive Booking-to-Payment UI Flow
- **Context**: The product owner requested eliminating all physical "in-chamber" concepts and pivoting doctor consultations to strictly online teleconsultation across Bangladesh, paired with an interactive appointment booking and payment flow.
- **Decision**:
  1. Eliminate all physical "in-chamber" concepts, physical chamber addresses, and physical area constraints from doctor discovery cards, profile screens, and filter sheets.
  2. Highlight "Online Video Consultation" across Bangladesh on all doctor cards and profiles.
  3. Implement an interactive appointment booking sheet (`DoctorBookingSheet`):
     - Date selection (interactive choice chips for upcoming dates)
     - Time slot selection (interactive choice chips for online slots)
     - Multi-line symptoms description input field with quick symptom suggestion tags
  4. Implement an interactive Payment UI (`BookingStep.payment`):
     - Displays consultation summary (Doctor, specialty, schedule, symptoms, total fee)
     - Payment method selector supporting popular Bangladesh MFS (bKash, Nagad) and Debit/Credit Cards
     - Demo payment processing transition leading to an appointment confirmation state with video consultation link details.
- **Status**: Approved (Owner-Approved Decision).

### ADR-08: Community Health Editorial Publication Experience
- **Context**: The Community tab previously displayed an intentional "Coming Soon" placeholder under ADR-06. The product owner approved replacing this placeholder with a clean, editorial health-content reading experience published by verified doctors and authorized Arunivo staff.
- **Decision**:
  1. Replace the Coming Soon screen in `MainShell` with `CommunityFeedScreen`.
  2. Implement an editorial healthcare journal with:
     - Compact introduction ("Health knowledge, thoughtfully shared."), search bar, and topic filter chips (All, Everyday wellness, Nutrition, Mental wellbeing, Family health, Blood donation).
     - Thoughtfully spaced vertical feed of rich editorial cards with cover photography, reading-time estimates, topic badges, and independent tap actions for reading and engagement.
     - Dedicated single article detail screen (`ArticleDetailScreen`) with structured sections, bulleted guidance, key takeaway box, and educational medical disclaimer ("For general health education only. This content is not a substitute for advice from a qualified medical professional.").
     - Synchronized in-memory like/unlike state and counts between feed and detail views (`CommunityStateController`).
     - Reader reflection comments section with validation, character limits, demo identity, and demo comment reporting (`ReportCommentSheet`).
     - Cross-platform share sheet (`CommunityShareSheet`) with clipboard copy fallbacks for article summary and simulated links.
  3. Boundaries: General readers do not have public post authoring or open social feed capabilities. Zero Supabase or external network calls; in-memory state only.
- **Status**: Approved (Owner-Approved Decision).

### ADR-09: Contextual Patient Dashboard Navigation Shell with Dedicated Five-Destination Bar
- **Date**: 2026-10-29
- **Context**: The main Arunivo application shell uses four persistent destinations: Home | Doctors | Blood | Community. Tapping the profile avatar in the floating home header opens the personal healthcare workspace (Patient Dashboard). A unified single-bottom-bar approach across disparate contexts creates navigation cognitive load and cramps tab labels.
- **Decision**:
  1. Establish a dedicated contextual navigation shell (`PatientDashboardScreen`) hosting exactly five destinations:
     - **Appointments** (`Icons.calendar_today_rounded`): Default landing screen with filter chips (Upcoming, Past, Cancelled), fictional sample cards, appointment details bottom sheet with status timeline, prescription linking, local cancellation preview, and "Find a doctor" empty state.
     - **Prescriptions** (`Icons.receipt_long_rounded`): Digital prescriptions list with search, status badges (Finalized, Amended), detailed prescription preview sheet with non-clinical demo content, structured medication cards, clinical advice, and an honest "Not available in this demo" PDF export notice.
     - **Requests** (`Icons.water_drop_rounded`): User's voluntary blood requests with active/history separation, "Create request" opening the existing `BloodRequestBottomSheet`, and "View details" opening the existing `RequestDetailsScreen`.
     - **Donor** (`Icons.volunteer_activism_rounded`): Dual-state voluntary donor profile. State A (Unregistered with "Become a donor" opening `DonorOnboardingBottomSheet`) and State B (Registered profile details, contact preferences, tracking entry point to `DonationTrackingScreen`, and mandatory clinical assessment disclaimer: "Donation suitability is assessed by qualified staff at the facility.").
     - **Settings** (`Icons.settings_rounded`): Clean grouped settings layout covering Account (personal/contact info), Preferences (local notification toggles, language preview dialog), and Privacy & Support (privacy notice, terms of use, about dialog, and demo account status).
  2. Return to Home: A compact Home action in the Dashboard AppBar leading position (`tooltip: 'Back to Home'`, accessible label `'Return to Arunivo Home'`). Tapping it or using system back exits the Dashboard route cleanly and restores the main application's Home tab with the four main destinations intact.
  3. Shared State Reuse: Reuses `BloodStateController` and `AppointmentsStateController` without copying or desynchronizing blood requests or donor profile data.
  4. Isolation: Never renders two bottom bars simultaneously. Strictly UI-only local demonstration data; zero Supabase or external network calls.
- **Status**: Approved (Owner-Approved Decision).

---

## 2. Unresolved Product Questions & Open Decisions

The following items remain open for product owner decision and specification:

### OD-01: Online Payment Scope & Payment Gateway Provider
- **Open Questions**:
  - Should the initial MVP support online advance consultation fee payment, or should payment be settled in person at the chamber/hospital?
  - If online payment is included, which local gateway aggregator or direct MFS provider in Bangladesh (e.g., bKash Merchant API, Nagad, SSLCommerz, Shurjopay) will be used?
  - What is the refund policy for canceled appointments or doctor no-shows?
- **Status**: Open.

### OD-02: Video Consultation Inclusion in Initial MVP
- **Open Questions**:
  - Will video consultation be part of the initial MVP release, or will the pilot focus strictly on in-person chamber visits?
  - If video consultation is approved, which WebRTC/communications provider (e.g., Agora, LiveKit, Daily.co) will be selected?
- **Status**: Open.

### OD-03: Appointment Slot Locking and Expiration Policy
- **Open Questions**:
  - How long should a patient hold a slot while completing a booking request before it is released to other users?
  - What is the maximum time a doctor has to accept/reject a pending appointment before automatic expiration?
  - What are the cutoff windows for patient-initiated appointment cancellations?
- **Status**: Open.

### OD-04: Prescription Amendment & Versioning Mechanism
- **Open Questions**:
  - Once a prescription is finalized, should amendments create an immutable append-only version record (e.g., v1, v2) with change logs, or can the doctor add an addendum note?
  - How should patient notifications behave when a prescription is amended?
- **Status**: Open.

### OD-05: Blood Request Moderation SLA & Donor Contact Privacy Flow
- **Open Questions**:
  - What is the workflow for emergency blood request moderation (e.g., admin manual approval vs automated keyword filter with post-moderation)?
  - How are donor phone numbers disclosed to requesters (e.g., one-click consent notification, in-app chat, or masked forwarding)?
- **Status**: Open.
