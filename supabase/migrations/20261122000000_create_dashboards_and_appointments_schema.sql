-- Migration: Clean backend architecture for Patient & Doctor Dashboards
-- 1. Harden public.hospitals (read-only for anon/authenticated)
-- 2. Auto-prune expired rate limits in custom_auth.increment_rate_limit
-- 3. Create public.doctor_profiles, public.appointments, and public.prescriptions

DROP POLICY IF EXISTS "Allow insert hospitals" ON public.hospitals;

CREATE OR REPLACE FUNCTION custom_auth.increment_rate_limit(
  p_key text,
  p_window_seconds integer
)
RETURNS TABLE(current_points integer, expire_at timestamptz)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = custom_auth, pg_temp
AS $$
DECLARE
  v_now timestamptz := now();
  v_new_expire timestamptz := v_now + make_interval(secs => p_window_seconds);
BEGIN
  -- Opportunistically prune expired rows older than 24 hours
  DELETE FROM custom_auth.auth_rate_limits
  WHERE custom_auth.auth_rate_limits.expire_at < (v_now - interval '24 hours');

  RETURN QUERY
  INSERT INTO custom_auth.auth_rate_limits AS rl (key, points, expire_at, created_at)
  VALUES (p_key, 1, v_new_expire, v_now)
  ON CONFLICT (key) DO UPDATE
    SET points = CASE
      WHEN rl.expire_at <= v_now THEN 1
      ELSE rl.points + 1
    END,
    expire_at = CASE
      WHEN rl.expire_at <= v_now THEN v_new_expire
      ELSE rl.expire_at
    END
  RETURNING rl.points AS current_points, rl.expire_at;
END;
$$;

-- =========================================================================
-- 1. public.doctor_profiles
-- =========================================================================
CREATE TABLE IF NOT EXISTS public.doctor_profiles (
  user_id text PRIMARY KEY,
  full_name text NOT NULL,
  bmdc_number text NOT NULL DEFAULT 'A-00000',
  specialty text NOT NULL DEFAULT 'Cardiology & Internal Medicine',
  degrees text NOT NULL DEFAULT 'MBBS, FCPS',
  designation text NOT NULL DEFAULT 'Senior Consultant & Specialist',
  experience_years integer NOT NULL DEFAULT 8,
  chamber_hospital text NOT NULL DEFAULT 'Labaid Specialized Hospital',
  chamber_area text NOT NULL DEFAULT 'Dhanmondi, Dhaka',
  chamber_room text NOT NULL DEFAULT 'Room 402, 4th Floor',
  visiting_days text NOT NULL DEFAULT 'Mon - Fri',
  visiting_start_time text NOT NULL DEFAULT '04:00 PM',
  visiting_end_time text NOT NULL DEFAULT '09:00 PM',
  new_patient_fee integer NOT NULL DEFAULT 1000,
  follow_up_fee integer NOT NULL DEFAULT 700,
  verification_status text NOT NULL DEFAULT 'unverified',
  verification_docs jsonb NOT NULL DEFAULT '[]'::jsonb,
  about_bio text NOT NULL DEFAULT 'Dedicated specialist providing evidence-based patient care across Bangladesh.',
  avatar_url text,
  rating numeric(3,2) NOT NULL DEFAULT 5.00,
  reviews_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_doctor_profiles_specialty
  ON public.doctor_profiles(specialty, verification_status);

ALTER TABLE public.doctor_profiles ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'doctor_profiles' AND policyname = 'Allow all doctor_profiles'
  ) THEN
    CREATE POLICY "Allow all doctor_profiles"
      ON public.doctor_profiles
      FOR ALL
      TO anon, authenticated
      USING (true)
      WITH CHECK (true);
  END IF;
END $$;

GRANT ALL ON public.doctor_profiles TO anon, authenticated, service_role;

-- =========================================================================
-- 2. public.appointments (includes patient review columns)
-- =========================================================================
CREATE TABLE IF NOT EXISTS public.appointments (
  id text PRIMARY KEY,
  reference_number text NOT NULL,
  patient_user_id text,
  patient_name text NOT NULL DEFAULT 'Patient',
  patient_details text NOT NULL DEFAULT '29 yrs • Male • Dhaka',
  patient_blood_group text NOT NULL DEFAULT 'O+',
  patient_phone text NOT NULL DEFAULT '+880 1700-000000',
  patient_vitals text NOT NULL DEFAULT 'BP: 120/80 mmHg • HR: 74 bpm',
  patient_allergies text NOT NULL DEFAULT 'None known',
  patient_chronic_conditions text NOT NULL DEFAULT 'None reported',
  doctor_user_id text,
  doctor_name text NOT NULL,
  specialty text NOT NULL,
  doctor_avatar text NOT NULL DEFAULT 'assets/images/doctor_tanvir.jpg',
  appointment_date timestamptz NOT NULL,
  time_slot text NOT NULL,
  chamber_or_hospital text NOT NULL,
  consultation_type text NOT NULL DEFAULT 'Online Video Consultation',
  status text NOT NULL DEFAULT 'pending',
  symptoms_summary text NOT NULL,
  consultation_fee numeric(10,2) NOT NULL DEFAULT 1000,
  prescription_id text,
  cancellation_reason text,
  review_rating numeric(3,2),
  review_comment text,
  review_tags jsonb,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_appointments_patient
  ON public.appointments(patient_user_id, appointment_date DESC);

CREATE INDEX IF NOT EXISTS idx_appointments_doctor
  ON public.appointments(doctor_user_id, status, appointment_date DESC);

ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'appointments' AND policyname = 'Allow all appointments'
  ) THEN
    CREATE POLICY "Allow all appointments"
      ON public.appointments
      FOR ALL
      TO anon, authenticated
      USING (true)
      WITH CHECK (true);
  END IF;
END $$;

GRANT ALL ON public.appointments TO anon, authenticated, service_role;

-- =========================================================================
-- 3. public.prescriptions
-- =========================================================================
CREATE TABLE IF NOT EXISTS public.prescriptions (
  id text PRIMARY KEY,
  reference_number text NOT NULL,
  appointment_id text NOT NULL,
  doctor_user_id text,
  patient_user_id text,
  doctor_name text NOT NULL,
  doctor_specialty text NOT NULL,
  doctor_designation text NOT NULL DEFAULT 'Senior Consultant & Specialist',
  doctor_hospital text NOT NULL DEFAULT 'Dhaka Medical College Hospital',
  doctor_bmdc text NOT NULL DEFAULT 'BMDC Reg #A-58210',
  patient_name text NOT NULL,
  patient_age text NOT NULL DEFAULT '29 Yrs',
  patient_gender text NOT NULL DEFAULT 'Male',
  patient_symptoms text NOT NULL,
  patient_vitals text,
  appointment_date timestamptz NOT NULL,
  prescription_date timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'finalized',
  version_number integer NOT NULL DEFAULT 1,
  amendment_reason text,
  clinical_impression text NOT NULL,
  medications jsonb NOT NULL DEFAULT '[]'::jsonb,
  clinical_advice jsonb NOT NULL DEFAULT '[]'::jsonb,
  follow_up_note text NOT NULL,
  next_follow_up text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_prescriptions_patient
  ON public.prescriptions(patient_user_id, prescription_date DESC);

CREATE INDEX IF NOT EXISTS idx_prescriptions_appointment
  ON public.prescriptions(appointment_id);

ALTER TABLE public.prescriptions ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'prescriptions' AND policyname = 'Allow all prescriptions'
  ) THEN
    CREATE POLICY "Allow all prescriptions"
      ON public.prescriptions
      FOR ALL
      TO anon, authenticated
      USING (true)
      WITH CHECK (true);
  END IF;
END $$;

GRANT ALL ON public.prescriptions TO anon, authenticated, service_role;

