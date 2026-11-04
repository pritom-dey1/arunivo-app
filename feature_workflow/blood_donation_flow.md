# Arunivo Blood Donation Experience & Comprehensive Architecture Specification

## 1. Executive Summary & Core Mission
The **Arunivo Blood Support Experience** is designed to provide a dignified, scam-resistant, privacy-conscious, and legally compliant blood donation matching network across Bangladesh. 

Unlike informal social media groups (e.g., Facebook posts) prone to extortion, fraud, and phone number harassment, Arunivo implements an end-to-end coordinated system that protects both the patient's family and the voluntary blood donor.

---

## 2. Real-World Landscape & Threat Analysis (Bangladesh Healthcare Context)

### 2.1 Threat Modeling & Scam Prevention (অ্যান্টি-স্ক্যাম ও নিরাপত্তা ব্যবস্থা)

| Scam / Safety Threat | Real-World Mechanism | Arunivo Architectural Safeguard |
| :--- | :--- | :--- |
| **1. "বিকাশে অগ্রিম গাড়ি ভাড়া" স্ক্যাম** *(Most Common)* | Fraudster contacts desperate relatives claiming to be on the way to the hospital, requesting ৳300–৳1000 via bKash/Nagad for urgent transport/CNG fare, then switches off the phone. | **Zero-Advance-Payment Warning System**: Prominent red banner above phone numbers: *"সতর্কতা: রক্তদান সম্পূর্ণ নিঃস্বার্থ ও স্বেচ্ছাসেবী। যাতায়াত বা কোনো অজুহাতে অগ্রিম বিকাশ/নগদে টাকা দেবেন না।"* Instant **"Report Fraud / Extortion"** trigger to cancel offer and flag suspicious accounts. |
| **2. পেশাদার রক্ত বিক্রেতা ও দালাল চক্র** | Unhealthy or drug-dependent commercial sellers attempting to sell blood, repeatedly donating within short intervals (endangering recipient and donor). | **Strict 90-Day Automatic Cooldown**: System locks donor out from making new donation offers for 90 days after each verified donation. Limit of 1–2 concurrent active offers. |
| **3. নারী ডোনারদের প্রাইভেসি ও ফোন নম্বর হয়রানি** | Unscrupulous users harvesting phone numbers from open public lists to send spam calls/messages. | **Two-Way Handshake Privacy**: No public donor telephone list. Phone numbers are unmasked **only** when a donor submits an offer and the patient/requester explicitly taps **"Accept Offer"**. Masked as `+880 17••-••••••` otherwise. |
| **4. ভুয়া ও পুরনো রিকোয়েস্ট (Stale Emergencies)** | Blood is already arranged, but the request circulates for weeks, wasting donors' time and causing panic. | **Hospital Slip Verification Badge** (optional trust boost) + **Automatic Expiry Engine**: Requests auto-expire once the specified surgery/transfusion deadline passes. |
| **5. রক্তের গ্রুপ গরমিল ও অপ্রাসঙ্গিক অফার** | Incompatible donors rushing to the hospital only to be turned away at the cross-matching lab. | **Smart Compatibility Guard**: System checks ABO/Rh compatibility rules before enabling the "I Want to Donate" action. |

### 2.2 Legal & Medical Compliance (Bangladesh Safe Blood Transfusion Act, 2002)

1. **Strictly Non-Remunerated (স্বেচ্ছাসেবী ও অবাণিজ্যিক):** Under Bangladeshi law, selling or brokering blood for money is a criminal offense. Arunivo operates strictly as a non-commercial voluntary matching tool.
2. **Clarification on Hospital Laboratory Charges:** Arunivo educates users that while the blood donation itself is free, standard hospital blood bank processing fees (blood bag, 5 mandatory screening tests: HIV, Hepatitis B, Hepatitis C, Syphilis, Malaria, and Cross-matching) are paid directly to the hospital counter by the patient, never to the voluntary donor.
3. **Medical Eligibility Disclaimer:** Arunivo does not declare any donor "medically fit". Medical screening (Hemoglobin >= 12.5 g/dL, blood pressure, pulse, weight >= 45 kg, screening tests) is strictly the prerogative of hospital transfusion medicine specialists.

---

## 3. End-to-End Workflow Architecture (৫-ধাপের আর্কিটেকচার)

```mermaid
flowchart TD
    subgraph S1["Step 1: Voluntary Donor Onboarding & Eligibility"]
        D1["User Onboards as Donor<br/>(Group, District, Area, Age, Last Donation Date)"] --> D2{"Last Donation Date<br/>>= 90 Days Ago?"}
        D2 -- "Yes / Never Donated" --> D3["Status: Ready to Donate (Active)"]
        D2 -- "No (< 90 Days)" --> D4["Status: Cooling Down (Locked with Countdown)"]
    end

    subgraph S2["Step 2: Emergency Request Creation (Patient / Family)"]
        R1["Select Blood Group, Component<br/>(Whole Blood, Platelets, Plasma, PRBC), Bags"] --> R2["Hospital Name, Ward/Bed, Area, District,<br/>Patient Diagnosis (Surgery/Dengue/Thalassemia)"]
        R2 --> R3["Optional: Hospital Requisition Slip Photo<br/>+ Contact Number + Anti-Scam Acknowledgment"]
        R3 --> R4["Published to Localized Blood Feed<br/>(Contacts Protected & Masked)"]
    end

    subgraph S3["Step 3: Smart Matching & Offer Submission (Donor)"]
        D3 --> M1["Donor Views Request in Feed"]
        M1 --> M2{"Blood Group Compatibility<br/>& Cooldown Check"}
        M2 -- "Compatible & Ready" --> M3["Donor Submits Offer with ETA & Note"]
        M2 -- "Incompatible / Cooldown" --> M4["Action Disabled with Explanatory Reason"]
    end

    subgraph S4["Step 4: Mutual Handshake & Hospital Coordination"]
        M3 --> T1["Requester Reviews Prospective Donors"]
        T1 --> T2["Requester Taps 'Accept Offer'"]
        T2 --> T3["Mutual Phone Unmasking + Anti-Scam bKash Warning"]
        T3 --> T4["Tracking Timeline: On the Way -> Arrived at Hospital -> Screening"]
        T4 --> T5{"Hospital Cross-match & Test"}
        T5 -- "Passed" --> T6["Donation Completed"]
        T5 -- "Low Hb / BP Issue" --> T7["Medically Deferred (Dignified Close)"]
    end

    subgraph S5["Step 5: Confirmation, Automated Cooldown & Appreciation"]
        T6 --> C1["Requester Taps 'Confirm Blood Received' + Thank You Note"]
        C1 --> C2["Request Units Collected Incremented (+1)"]
        C1 --> C3["Donor Automatically Placed on 90-Day Cooldown"]
        C1 --> C4["Digital Certificate of Appreciation Added to Donor History"]
    end
```

---

## 4. Key Lifecycle States & Database Entities

### 4.1 Blood Request Entity (`blood_requests`)
- `id`: UUID (Primary Key)
- `patient_user_id`: UUID (Foreign Key to `app_users`)
- `blood_group`: Enum (`A+`, `A-`, `B+`, `B-`, `AB+`, `AB-`, `O+`, `O-`)
- `component_type`: Enum (`whole_blood`, `platelets`, `prbc`, `plasma`)
- `units_requested`: Integer (>= 1)
- `units_collected`: Integer (Default: 0)
- `hospital_name`: String
- `hospital_ward_bed`: String (Optional)
- `district`: String
- `area`: String
- `patient_diagnosis`: String (e.g., "Emergency C-Section", "Dengue Hemorrhagic", "Cardiovascular Surgery")
- `required_datetime`: Timestamp with timezone
- `urgency`: Enum (`standard`, `urgent`)
- `contact_name`: String
- `contact_phone`: String (Protected by RLS)
- `hospital_slip_url`: String (Optional, private storage)
- `status`: Enum (`pending_review`, `active`, `fulfilled`, `cancelled`, `expired`)
- `created_at`: Timestamp

### 4.2 Donor Profile Entity (`donor_profiles`)
- `id`: UUID (Primary Key)
- `user_id`: UUID (Unique, Foreign Key to `app_users`)
- `blood_group`: Enum
- `district`: String
- `area`: String
- `is_available`: Boolean
- `last_donation_date`: Date (Optional)
- `cooldown_until`: Date (Calculated: `last_donation_date + 90 days`)
- `total_donations_count`: Integer (Default: 0)
- `created_at`: Timestamp

### 4.3 Donation Offer Entity (`donation_offers`)
- `id`: UUID (Primary Key)
- `request_id`: UUID (Foreign Key to `blood_requests`)
- `donor_user_id`: UUID (Foreign Key to `app_users`)
- `status`: Enum:
  - `offer_sent` (Awaiting requester acceptance)
  - `accepted` (Mutual handshake confirmed, contacts visible)
  - `on_the_way` (Donor traveling to hospital)
  - `arrived_at_hospital` (Donor at transfusion lab)
  - `donation_completed` (Donor reports finished)
  - `confirmed_by_recipient` (Final fulfillment confirmed)
  - `medically_deferred` (Hospital lab rejected due to Hb/BP)
  - `withdrawn` (Donor or requester cancelled)
- `estimated_arrival_time`: String (Optional)
- `donor_message`: Text (Optional)
- `recipient_thank_you_note`: Text (Optional)
- `created_at`: Timestamp

---

## 5. UI/UX Interaction Standards

1. **Dignified & Calm Visuals:** No graphic photos, blood bags, or needles. Clean Arunivo deep red (`#DC2626` / `#991B1B`) accents paired with frosted glass styling and high-contrast typography.
2. **Transparent Contact Unmasking:** The contact card displays an explanation: *"Phone number revealed exclusively because this offer was accepted."*
3. **Emergency Quick-Call Integration:** Standard `tel:` launcher with safety warning dialog.
4. **Certificate Export:** Completed donations generate a commemorative digital certificate with unique certificate serial number, hospital name, and date.

