# Blood Support Experience & Flow Specification — Arunivo Mobile App

## 1. Overview
The Arunivo Blood Support experience provides a calm, dignified, and trustworthy interface connecting patients in need of voluntary blood support with prospective donors across Bangladesh. 

This implementation is a local, in-memory UI prototype adhering strictly to:
- **Zero backend connectivity**: No Supabase initialization, API credentials, or remote database tables.
- **Single-account concept**: A user is a person who can simultaneously seek blood support and volunteer as a prospective donor.
- **Dignified aesthetics**: Avoids graphic blood imagery, needles, alarming visuals, and fake countdowns. Restrained red accents communicate blood support without inducing anxiety.
- **Strict privacy boundaries**: Protects personal contact details and donor identities from public disclosure.

---

## 2. Core Flows

```mermaid
graph TD
    A[Blood Home] -->|Find blood| B[Request Creation Sheet]
    B -->|Submit| C[Local Request: Pending Review]
    
    A -->|Be a donor| D[Donor Onboarding Sheet]
    D -->|Save profile| E[Saved Donor Profile]
    
    A -->|Request Card: I want to donate| F{Donor Profile Exists?}
    F -->|No| D
    D -->|Complete| G[Donation Offer Sheet]
    F -->|Yes| G
    G -->|Confirm Offer| H[Donation Tracking Screen]
    
    A -->|Request Card: View details| I[Request Details Screen]
    I -->|Donation Coordination| H
```

### Flow A: Blood Request Creation
1. **Entry Point**: Tapping **"Find blood"** in the hero section opens a modal bottom sheet (`BloodRequestBottomSheet`).
2. **Step 1 — Blood Requirement**: Requester selects required blood group (A+, A-, B+, B-, AB+, AB-, O+, O-), required unit count (validated strictly positive integer), required date and time, and requester-reported urgency (*Standard* vs. *Urgent*). Helper copy clarifies that urgency is self-reported, not clinically verified.
3. **Step 2 — Hospital & Contact**: Requester enters hospital name, district/city, area/thana, contact person name, contact phone number, optional relationship to patient, and an optional coordination note. Form explicitly instructs users not to include sensitive diagnostic or identity documents.
4. **Step 3 — Review & Consent**: Requester reviews a clear disclosure of what will be public (hospital, units, blood group, area, required time) vs. what remains private (contact phone numbers). Submits with explicit authorization acknowledgement and acceptance of the platform disclaimer (*"Arunivo does not guarantee blood availability"*).
5. **Outcome**: The new request is created locally in `BloodStateController` with status `Pending review`. It immediately appears in the local feed and in the requester's "My requests" filter. Donation offers are disabled until approved.

### Flow B: Voluntary Donor Onboarding & Profile Reuse
1. **Entry Point**: Tapping **"Be a donor"** in the hero section opens `DonorOnboardingBottomSheet`.
2. **Step 1 — Basic Information**: Full name, mobile number, district/city, and area/thana.
3. **Step 2 — Donor Information**: Self-reported blood group, last donation date (or *"I have not donated before"*), willingness to be contacted, and optional preferred area for coordination.
4. **Step 3 — Privacy & Acknowledgements**: Contact-sharing consent, urgent request alert preference, and mandatory facility clinical assessment acknowledgement (*"Final donation suitability is assessed exclusively by qualified medical staff at the donation facility"*).
5. **Outcome**: Saves profile in `BloodStateController`. Hero button adapts to **"Donor profile"**, which opens `DonorProfileSheet` for active/pause toggles without forcing users through redundant onboarding.

### Flow C: Request-Specific Donation Offer
1. **Entry Point**: Tapping **"I want to donate"** on an active request card.
2. **Onboarding Gate**: If the user has not onboarded as a donor, `DonorOnboardingBottomSheet` opens first. Upon completion, it automatically proceeds to the donation offer review with request context preserved.
3. **Offer Review**: Shows request summary (hospital, units, location, required time), donor's self-reported blood group, optional estimated arrival time, and optional short coordination message. Requires explicit consent to disclose phone number to the requester for coordination.
4. **Submission**: Recorded in local state. The request card updates its action to **"View my offer"** with duplicate offer prevention. Immediately opens `DonationTrackingScreen`.

### Flow D: Request Details & Coordination
1. **Entry Point**: Tapping **"View details"** on any card.
2. **Content**: Hospital name, district/area, units requested vs. collected, creation timestamp, safe coordination notes, and privacy-conscious contact card.
3. **Contact Privacy**: Contact phone number is masked until mutual offer confirmation or view authorization is granted.
4. **Action**: Provides dynamic CTAs based on user role (Donate, View Offer, Open Timeline, or Awaiting Review).

### Flow E: Feed Filtering & Filter Bottom Sheet
1. **Entry Point**: Tapping the **"Filter"** button with `Icons.tune_rounded` in the Blood requests heading. If active filters exist, it displays an active count badge.
2. **Filter Panel (`BloodFilterSheet`)**: Opens a modal bottom sheet matching `DoctorFilterSheet` design standards:
   - **Blood Group**: FilterChips for `A+`, `A-`, `B+`, `B-`, `AB+`, `AB-`, `O+`, `O-`.
   - **District / Area**: FilterChips for nationwide districts (`Dhaka`, `Chattogram`, `Sylhet`, `Rajshahi`, `Khulna`).
   - **Urgency Level**: FilterChips for `Urgent Only` and `Standard`.
   - **Actions**: "Reset All" resets criteria; "Show Requests" applies criteria and updates the feed.
3. **Active Tags & Removal**: Applied filters are rendered as removable tag chips on the main screen (`Group: A+`, `District: Dhaka`, etc.) with a "Clear All" button.

---

## 3. Separation of Concerns in Tracking

To avoid clinical and operational ambiguity, the prototype strictly decouples three distinct lifecycle concepts in `BloodStateController`:

| Concept | States | Key Rule |
| :--- | :--- | :--- |
| **1. Blood Request Status** | `pendingReview`, `active`, `fulfilled`, `expired`, `cancelled`, `rejected` | Governs card availability in public feed. Only administrators or requesters can close or fulfill requests. |
| **2. Donation Offer Progress** | `offerSent`, `coordinationConfirmed`, `onTheWay`, `arrivedAtHospital`, `donationStarted`, `donationReportedComplete`, `withdrawn` | Self-reported timeline milestones by the voluntary donor. A donor reporting completion does **not** equal hospital verification. |
| **3. Requester Receipt Confirmation** | `awaitingConfirmation`, `bloodReceived`, `notReceivedNeedsFollowUp` | Explicit acknowledgment by the requester. A single donor completing donation does not automatically fulfill multi-unit requests. |

### Tracking Timeline UI
- Features a vertical timeline with icons, status titles, actor attribution (e.g., *"Reported by donor · 10:30 AM"*), and helper descriptions.
- Includes a development-only role preview switch (**Donor View** vs. **Requester View**) to test transition actions from both perspectives.
- Allows offer withdrawal with confirmation and handles discrepancies calmly (*"Not received / needs follow-up"*) without erasing donor logs.

---

## 4. Privacy & Safety Boundaries
- **No Public Phone Numbers**: Patient and donor mobile numbers are never rendered on public feed cards.
- **Explicit Consent**: Contacts are only revealed upon mutual offer coordination.
- **No Medical History Collection**: Arunivo does not collect national IDs, clinical records, or private diagnostic history.
- **No Eligibility Calculator**: The app does not claim a donor is medically eligible based on an algorithm. All medical suitability is deferred to hospital staff.

---

## 5. Prototype Limitations & Unresolved Operational Decisions
1. **In-Memory Volatility**: State resets on app restart.
2. **Hospital Verification**: The prototype relies on self-reported updates. Real hospital laboratory confirmation systems require integration with blood bank information systems (BBIS).
3. **Moderation SLA**: Real production requires administrative moderation workflows before requests go from `pendingReview` to `active`.
4. **Multi-Unit Fulfillment Protocol**: Resolving how many confirmed donations satisfy an urgent multi-unit surgery request before auto-closing.
