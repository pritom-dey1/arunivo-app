# Arunivo Scope & Requirements Baseline

## 1. Executive Summary & Market Context
- **Product Name**: Arunivo
- **Geography**: Bangladesh
- **Target Market**: Nationwide Bangladesh (Owner-approved decision). Arunivo is strategically architected for patients, doctors, and voluntary blood donors across Bangladesh. Chattogram is one supported location utilized for initial prototype demonstration and sample fixtures, not an exclusive or restricted market.
- **Current Development Phase**: Phase 2 — Core Patient Discovery UI & Animated Launch Experience
- **Target Platform**: Flutter Mobile Application (Android / iOS)

> **Operational Scope & Nationwide Positioning**:
> - A nationwide target is a core product strategy, not a claim that Arunivo is already operational in all 64 districts or currently maintains active nationwide doctor/donor networks.
> - Prior statements restricting the target market or pilot strictly/exclusively to Chattogram are superseded.
> - Chattogram remains a representative sample dataset for prototype validation and UI review.

---

## 2. Confirmed MVP Scope (Baseline)

The minimum viable product centers around three foundational user personas and one operational function:

### 2.1 Patient Scope
- **Identity & Profile**: Email/phone registration, authentication, personal demographic profile.
- **Doctor Discovery**: Search, browse, and filter verified doctors by medical specialty, district/area (with Chattogram sample areas in prototype), consultation fee, and consultation schedule.
- **Appointment Scheduling**: Select available chamber slot, submit appointment request, and receive status updates.
- **Prescription Access**: View verified, finalized digital prescriptions created by the attending doctor for completed appointments.
- **Blood Request Creation**: Submit urgent localized requests for blood with specified hospital, unit requirement, and patient contact.

### 2.2 Doctor Scope
- **Professional Registration**: Submission of medical degrees, specialty, chamber locations across Bangladesh, fees, and Bangladesh Medical and Dental Council (BMDC) registration details.
- **Credential Verification**: Secure upload of verification credentials; visibility into administrative approval status.
- **Schedule & Appointment Management**: Set chamber availability, review incoming patient appointment requests, confirm appointments, mark completed or no-show.
- **Clinical Prescriptions**: Author, save drafts, and finalize structured digital prescriptions for completed appointments assigned to the doctor.

### 2.3 Blood Donor Scope
- **Donor Registration**: Opt-in voluntary registry specifying blood group, district/area within Bangladesh, and last donation date.
- **Availability Management**: Toggle active/inactive donation availability.
- **Blood Request Feed**: View verified active blood requests matching group and geographical vicinity.
- **Privacy Consent**: Explicit control over whether phone contact is visible or shared.

### 2.4 Administrative & Moderation Scope (Operational)
- **Doctor Verification**: Administrative review and approval/rejection of doctor BMDC credentials.
- **Blood Request Moderation**: Review of submitted blood requests to prevent spam and duplicate postings before widespread distribution.
- **Audit Logging**: Traceable event logs for all verification changes, prescription amendments, and account status transitions.

### 2.5 Geographic Architecture & Location Scope Principles
- **Dynamic Nationwide Selection**: Future location selection must support locations across Bangladesh (divisions, districts, and municipalities). Client code must not permanently hardcode Chattogram as every user's location.
- **Honest Location Empty States**: Nationwide targeting does not assume or require active doctors or donors in every district at launch. When a user selects a district or area with no registered doctors or donors, the UI must honestly communicate that no verified providers are currently registered in that area.
- **Data & Localization Boundaries**: The underlying administrative location hierarchy and Bengali/English localization remain separate future implementation decisions. Do not invent an artificial pilot schedule or rollout calendar.

### 2.6 Mobile Navigation & Patient Dashboard Architecture (Approved ADR-06)
- **Four-Destination Bottom Navigation**: Exactly four persistent destinations in order:
  1. `Home`: Redesigned mobile home screen with official logo header, accessible avatar, animated hero vector, search entry, specialty shortcuts, doctor preview, and voluntary blood-support highlight.
  2. `Doctors`: Verified doctor discovery with multi-criteria filtering and BMDC credentials.
  3. `Blood`: Voluntary blood donor directory and hospital blood-request coordination across Bangladesh.
  4. `Community`: Intentional, polished "Coming soon" placeholder. UI-only navigation placeholder; strictly no posts, comments, chat, feeds, moderation, or backend implementation.
- **Patient Dashboard**:
  - Accessible via the tappable circular profile avatar in the Home top header.
  - Hosts Profile summary placeholder, My appointments entry, My prescriptions entry, Voluntary donor profile entry, and Settings/Privacy entry.
  - Appointments and Profile are removed from the bottom navigation bar but remain accessible via the Dashboard.

> **Important**: Admin mobile screens are **not** confirmed for initial delivery. Administrative workflows will initially be handled via backend console or internal tools.

---

## 3. Account Roles & Non-Mutual Exclusivity
- **Multi-Role Capability**: A single individual may be both a Patient and an active Blood Donor. The data model and user experience must not treat Patient and Donor as mutually exclusive account types.
- **Doctor Accounts**: Require manual or automated administrative verification before doctor capabilities (public discovery, appointment acceptance, prescription authoring) are unlocked.
- **Role Elevation Barrier**: Regular users cannot self-assign verified doctor status or administrative access under any circumstance.

---

## 4. Unresolved Decisions & Open Product Questions

The following features were discussed during product conceptualization but remain **unresolved**:

| Item | Current Status | Unresolved Questions |
| :--- | :--- | :--- |
| **Online Payment** | Open Decision | Payment gateway provider in Bangladesh (e.g., bKash, Nagad, SSLCommerz), pre-payment vs in-person cash settlement, cancellation refund policies, escrow requirements. |
| **Video / Teleconsultation** | Open Decision | Initial release inclusion vs in-person only, third-party WebRTC/SDK provider selection, bandwidth resilience in Bangladesh networks. |
| **Slot Hold & Expiry** | Open Decision | Time window (e.g., 15 minutes) to hold an appointment slot before payment/confirmation, automated expiration of pending doctor reviews. |
| **Prescription Amendment Audit** | Open Decision | Specific database schema and UX for versioning amended prescriptions (e.g., append-only amendment notes vs versioned snapshots). |
| **Blood Request Expiry** | Open Decision | Automatic expiration duration (e.g., 24h, 48h) for emergency blood requests and escalation notification thresholds. |

*These items are recorded as open decisions to be resolved by the product owner; they are neither confirmed initial requirements nor permanently excluded features.*

---

## 5. Excluded Scope (Strict Out of Scope)
The following capabilities are **explicitly excluded** from the application roadmap until further notice:
1. **Pharmacy / Medicine Marketplace**: No medicine browsing, inventory management, e-commerce cart, or checkout.
2. **Medicine Delivery**: No courier dispatch, delivery rider tracking, or shipping logistics.
3. **AI Diagnosis / Generated Prescriptions**: No automated clinical diagnosis, AI symptom checkers, or automated medication generation.
4. **Diagnostic Booking**: No lab test scheduling, home sample collection, or diagnostic center billing.
5. **Health Insurance**: No third-party insurance claims or cashless coverage workflows.
6. **Public Doctor Ratings & Reviews**: No open star ratings, Yelp-style reviews, or subjective patient comments in the MVP.
7. **Social & Community Forums**: No open chat rooms, public feeds, or community social networking.
