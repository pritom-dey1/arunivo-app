# Arunivo Security Guidelines & Threat Model

## 1. Core Security Principles
As a healthcare application handling sensitive personal medical history, doctor credentials, and donor records, Arunivo implements defense-in-depth principles:
- **Zero Trust in the Client**: The mobile client is an untrusted environment. Reverse engineering, decompilation, and network inspection are assumed possible.
- **Backend Authority**: Authorization, access boundaries, and business constraints must be enforced server-side via Supabase Row-Level Security (RLS) policies and database functions.
- **Least Privilege Access**: Users, roles, and services receive only the minimum permissions necessary to perform their legitimate functions.

---

## 2. Row-Level Security (RLS) & Access Control
When Supabase tables are created in subsequent phases:
- **Mandatory RLS**: Every database table must have Row-Level Security enabled (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`). No table is ever left with default open access.
- **Direct Ownership Rules**:
  - `patients`: Can read and update only their own profile record.
  - `doctors`: Can update their profile and view appointments assigned to them. Public search is restricted to active, verified doctor profiles (`is_verified = true`).
  - `appointments`: Patients can select/insert only for themselves; doctors can read/update appointments where `doctor_id = auth.uid()`.
  - `prescriptions`: Draft prescriptions are restricted to the authoring doctor. Patients can select only finalized prescriptions linked to their own completed appointments.
  - `donors`: Public/search queries return only active donors who have granted consent. Phone numbers must remain masked unless explicit contact consent is verified.
- **No Self-Privileging**: The database schema must prevent users from updating fields such as `is_verified`, `role`, or `admin_notes` via column-level security or trigger-based validation.

---

## 3. Storage Security (Sensitive Documents)
- **Private Buckets by Default**: Buckets storing BMDC certificates, doctor registration documents, national identity cards, and prescription PDFs must be set to `private`.
- **Signed URLs for Access**: Documents must only be accessed via short-lived, time-limited signed URLs generated through authorized Supabase Storage APIs.
- **Bucket RLS Policies**: Storage object policies must verify that only the document owner or an authorized administrator can read the underlying storage object.

---

## 4. Client Credential & API Key Management
- **No Service-Role Key in Mobile App**: The Supabase `service_role` key must **never** be included in the mobile codebase, asset bundles, environment files, or build parameters.
- **Nature of Publishable Keys**: The Supabase `anonKey` and Project URL will be embedded in the mobile client. They are public identifiers, not secrets. RLS policies must safeguard the data, not reliance on client-side key secrecy.
- **Limitations of `.env` and `--dart-define`**: Compiling secrets into mobile binaries (via `.env`, `--dart-define`, or string obfuscation) does **not** protect secrets from extraction by motivated actors. No confidential API secret should reside on the client.

---

## 5. Data Privacy & Logging Hygiene
- **Zero Sensitive Data in Logs**: Never log passwords, tokens, full phone numbers, national IDs, or patient medical histories to `debugPrint()`, standard output, or crash-reporting systems.
- **Test Fixtures & Mock Data**: Test fixtures must use synthesized, fictitious data. Never use real patient records, actual doctor BMDC credentials, or real phone numbers in test files.
- **Version Control Scrubbing**: No API keys, credentials, local keystores, or `.env` files may be committed to Git. The `.gitignore` must be strictly maintained.

---

## 6. Audit Logging & Compliance State
- **Audit Trails**: Critical operations require persistent audit logs with user ID, timestamp, IP/user-agent, and prior/new state:
  - Doctor verification status approval or rejection.
  - Prescription finalization and any subsequent amendments.
  - Blood request creation, approval, and closure.
  - Administrative role assignment and oversight actions.
- **Regulatory & Legal Status**: Formal legal review, clinical compliance, and Bangladesh data privacy validation (e.g., medical council regulations) remain **pending**. The project does not currently claim finalized regulatory certification.
