<p align="center">
  <img src="assets/images/arunivo_logo.png" alt="Arunivo Logo" width="160" />
</p>

<h1 align="center">Arunivo</h1>

<p align="center">
  <strong>A Unified Digital Healthcare Platform for Bangladesh</strong><br />
  Connecting Patients, BMDC-Verified Doctors, and Voluntary Blood Donors
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Archived%20Startup%20Project-slate?style=for-the-badge" alt="Status: Archived Startup Project" />
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.13.7-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/WebRTC-Video%20Consult-333333?style=for-the-badge&logo=webrtc&logoColor=white" alt="WebRTC" />
  <img src="https://img.shields.io/badge/Firebase-FCM%20Push-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase Cloud Messaging" />
</p>

---

> ### 📌 Project Status Notice
> **Arunivo** was conceived and engineered as a healthcare technology **startup project** aimed at simplifying access to verified medical care and emergency blood coordination in Bangladesh. Due to **internal reasons**, the team decided not to continue further with this initiative. This repository is preserved as an **archived showcase** of our product design, mobile architecture, and full-stack engineering work.

---

## Table of Contents

- [Overview](#overview)
- [Core Platform Experiences](#core-platform-experiences)
  - [Patient Experience](#patient-experience)
  - [Doctor Experience](#doctor-experience)
  - [Voluntary Blood Support Network](#voluntary-blood-support-network)
  - [Health Community & Realtime Notifications](#health-community--realtime-notifications)
- [Architecture & Tech Stack](#architecture--tech-stack)
- [Repository Structure](#repository-structure)
- [Security & Privacy Principles](#security--privacy-principles)
- [Getting Started](#getting-started)
- [Documentation](#documentation)
- [Disclaimer](#disclaimer)
- [Founding Team & Acknowledgments](#founding-team--acknowledgments)

---

## Overview

Healthcare discovery and urgent blood coordination in Bangladesh are often fragmented across informal referrals, social media posts, and unverified sources. **Arunivo** was designed to bring these essential workflows into a calm, trustworthy, privacy-first mobile experience built on **Flutter** and **Supabase**.

A single user account supports both **patient** and **voluntary blood donor** roles, while **doctors** go through a dedicated **BMDC (Bangladesh Medical and Dental Council)** verification workflow to manage consultations, schedules, digital prescriptions, and published health guidance.

---

## Core Platform Experiences

### Patient Experience
- **Secure Onboarding & Authentication** — Email/password authentication with OTP email verification, password reset, and secure token persistence via Supabase Edge Functions and `flutter_secure_storage`.
- **Verified Doctor Discovery** — Browse and filter BMDC-verified specialists by name, specialty (*General Medicine, Cardiology, Pediatrics, Gynecology, Dermatology, Orthopedics*), district/area, consultation fee, and availability.
- **Appointment Scheduling** — Pick dates and live time slots, attach symptom notes, benefit from automatic **30-day follow-up fee calculation**, and rely on database-level **atomic slot locking** to prevent double bookings.
- **In-App Video Consultations** — Join encrypted, in-app **WebRTC** video consultations with waiting lobby synchronization and live chat—no third-party meeting apps required.
- **Digital Prescriptions & PDF Export** — View finalized and version-amended prescriptions (`v2 Amended`) in the dashboard and export/share clean **A4 PDF** copies.
- **Ratings & Reviews** — Rate and review doctors after completed consultations to strengthen community trust.
- **Dedicated Patient Dashboard** — Unified 5-tab workspace for *Appointments*, *Prescriptions*, *Blood Requests*, *Donor Profile*, and *Settings*.

### Doctor Experience
- **BMDC Verification Workflow** — Multi-step credential submission with BMDC registration details, qualifications, consultation modes, and private document uploads.
- **Doctor Home & Practice Analytics** — Real-time view of today's consultations, patients waiting in the video lobby, consultation metrics, and practice insights.
- **Appointment & Schedule Management** — Approve or reject booking requests, launch video rooms, mark consultations as completed/no-show, and manage chamber details, visiting hours, and fees.
- **Digital Prescription Issuance** — Create, finalize, and issue auditable versioned amendments to clinical prescriptions during or after consultations.
- **Medical Editorial Publishing** — Verified doctors can author and publish educational health articles directly to the Community feed.

### Voluntary Blood Support Network
- **Structured Emergency Blood Requests** — Create requests specifying blood group, required units, urgency, date/time, and hospital using a nationwide **64-district Bangladesh hospital directory**.
- **Donor Onboarding & Safety Cooldown** — Register as a voluntary donor, toggle availability, and enforce a built-in **90-day recovery cooldown** after donations.
- **Privacy-First Two-Way Handshake** — Personal phone numbers remain masked by default and are disclosed only with explicit mutual coordination consent.
- **5-Stage Live Donation Tracking** — Track progress transparently across *Offer Sent → Confirmed → On the Way → Arrived → Completed*, with anti-scam reporting, medical deferral handling, and requester receipt confirmation.
- **Digital Donation Certificates** — Automated issuance of shareable digital appreciation certificates upon confirmed blood donation.

### Health Community & Realtime Notifications
- **Editorial Health Feed** — Searchable, topic-filtered health articles authored by verified doctors with likes, reader comments, sharing, and moderation reporting.
- **Notification Center & Push Alerts** — Real-time in-app and **Firebase Cloud Messaging (FCM)** push notifications for appointment updates, video lobby arrivals, and urgent blood requests.

---

## Architecture & Tech Stack

Arunivo follows a **feature-first modular architecture** paired with a serverless **Supabase** backend.

| Layer | Technology |
| :--- | :--- |
| **Mobile Framework** | Flutter (`dart ^3.13.7`), Material 3 custom design system |
| **Backend & Database** | Supabase (PostgreSQL, Row Level Security, Realtime, Storage) |
| **Serverless Functions** | Supabase Edge Functions (Deno / TypeScript) |
| **Authentication & Security** | Custom Edge Function Auth, OTP verification, `flutter_secure_storage` |
| **Video Teleconsultation** | `flutter_webrtc` with Supabase Realtime signaling & lobby sync |
| **Push Notifications** | Firebase Core & Firebase Cloud Messaging (`firebase_messaging`) |
| **Media & Storage** | `image_picker`, private Supabase Storage buckets for verification docs |
| **Networking & PDF** | `http`, custom A4 digital prescription PDF generator |
| **Quality Assurance** | `flutter_lints`, unit & widget tests via `flutter_test` |

---

## Repository Structure

```text
arunivo_app/
├── lib/
│   ├── app/                  # App-level routing & shell configuration
│   ├── core/                 # Theme, design tokens, Supabase & Firebase config, utils
│   ├── shared/               # Reusable cross-cutting UI widgets
│   └── features/
│       ├── appointments/     # Booking state, WebRTC video room, reviews
│       ├── auth/             # Sign up, login, OTP verification, password reset
│       ├── blood_requests/   # Emergency requests, 64-district directory, tracking, certificates
│       ├── community/        # Doctor-authored health articles, comments, sharing
│       ├── dashboard/        # Patient & doctor dashboards, analytics, profile editing
│       ├── doctor_verification/ # BMDC credential submission & document uploads
│       ├── doctors/          # Discovery, multi-criteria filtering, booking sheet
│       ├── donors/           # Voluntary donor onboarding & profile management
│       ├── home/             # Role-specific Patient & Doctor home screens
│       ├── notifications/    # In-app notification center & FCM integration
│       ├── prescriptions/    # Digital prescription viewer & A4 PDF export
│       ├── profile/          # Profile entry views
│       └── splash/           # Branded animated splash screen
├── supabase/
│   ├── migrations/           # PostgreSQL schema, RLS policies, Realtime & RPCs
│   └── functions/            # Auth, notification & payment Edge Functions
├── docs/                     # Architecture, scope, security, ADRs & flow specs
├── test/                     # Unit and widget test suites
└── assets/images/            # Brand logo, doctor avatars & editorial artwork
```

---

## Security & Privacy Principles

- **Row Level Security (RLS)** — Strict PostgreSQL policies enforce patient/doctor data isolation at the database level.
- **Least-Privilege Storage** — Sensitive verification documents (BMDC certificates, IDs) are isolated in private storage buckets.
- **Privacy by Default** — Blood donor and requester contact numbers remain masked until mutual consent is established.
- **Server-Side Secrets** — Privileged operations run exclusively through Supabase Edge Functions; service-role keys are never exposed to the client.
- **Non-Diagnostic Boundaries** — Arunivo is designed as a healthcare coordination and discovery platform, not a replacement for professional medical judgment or emergency services.

---

## Getting Started

> **Note:** Because this repository is archived, connecting to live backend services requires configuring your own Supabase and Firebase project credentials.

### Prerequisites
- Flutter SDK (stable channel supporting Dart `^3.13.7`)
- Android Studio / Xcode / VS Code with Flutter & Dart extensions
- Connected emulator, simulator, or physical device

### Local Setup

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/arunivo_app.git
cd arunivo_app

# 2. Install dependencies
flutter pub get

# 3. Verify connected devices
flutter devices

# 4. Run static analysis
flutter analyze

# 5. Run unit and widget tests
flutter test

# 6. Launch the application
flutter run
```

### Hot Reload & Hot Restart
While running `flutter run` in your terminal:
- Press **`r`** for Hot Reload
- Press **`R`** for Hot Restart
- Press **`q`** to quit

---

## Documentation

Detailed architectural and product documentation created during development is available in the repository:

| Document | Description |
| :--- | :--- |
| [context.md](context.md) | Product overview, target market, constraints, and operational boundaries |
| [AGENTS.md](AGENTS.md) | Engineering standards and contributor guidelines |
| [docs/architecture.md](docs/architecture.md) | Feature-first architecture, layer boundaries, and conventions |
| [docs/scope.md](docs/scope.md) | Product scope, persona capabilities, and design boundaries |
| [docs/security.md](docs/security.md) | Security model, RLS policies, and threat mitigations |
| [docs/blood-support-flow.md](docs/blood-support-flow.md) | 5-stage voluntary blood coordination workflow specification |
| [docs/decisions.md](docs/decisions.md) | Architectural Decision Records (ADRs) |
| [docs/development-workflow.md](docs/development-workflow.md) | Local development, testing, and quality-gate workflows |

---

## Disclaimer

This repository contains sample/prototype data (such as illustrative doctor profiles, BMDC numbers, and community articles) created strictly for demonstration and UI/UX evaluation. Arunivo is not an active healthcare provider, hospital, or emergency response service.

---

## Founding Team & Acknowledgments

Thank you to everyone who contributed time, research, design, and engineering effort to bring the **Arunivo** vision to life.

- **Pritom Dey** — Founder & CEO
- **Raduanul Rohan** — Co-Founder & Head of Tech Operations / Strategy
- **Kamrul Hassan Sowrub** — Co-Founder & Head of Research

---

<p align="center">
  Built with care for healthcare accessibility in Bangladesh. 🇧🇩<br />
  <sub>Repository archived — not actively maintained.</sub>
</p>
