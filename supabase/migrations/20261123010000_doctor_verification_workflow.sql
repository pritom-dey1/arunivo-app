-- Migration: Mandatory Doctor BMDC Verification Workflow & Document Storage
-- 1. Add verification metadata columns to public.doctor_profiles
-- 2. Clean default values for newly registered doctors (status defaults to 'unverified')
-- 3. Provision public storage bucket 'doctor-verification-docs' for BMDC & degree uploads

ALTER TABLE public.doctor_profiles
  ADD COLUMN IF NOT EXISTS medical_institution text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS consultation_mode text NOT NULL DEFAULT 'Online Video Consultation',
  ADD COLUMN IF NOT EXISTS verification_submitted_at timestamptz,
  ADD COLUMN IF NOT EXISTS rejection_reason text;

ALTER TABLE public.doctor_profiles
  ALTER COLUMN bmdc_number SET DEFAULT '',
  ALTER COLUMN specialty SET DEFAULT 'General Medicine',
  ALTER COLUMN degrees SET DEFAULT 'MBBS',
  ALTER COLUMN designation SET DEFAULT 'Consultant Physician',
  ALTER COLUMN experience_years SET DEFAULT 0,
  ALTER COLUMN chamber_hospital SET DEFAULT 'Not Configured Yet',
  ALTER COLUMN chamber_area SET DEFAULT 'Dhaka',
  ALTER COLUMN chamber_room SET DEFAULT 'Not Set',
  ALTER COLUMN visiting_days SET DEFAULT 'Sun - Thu',
  ALTER COLUMN visiting_start_time SET DEFAULT '05:00 PM',
  ALTER COLUMN visiting_end_time SET DEFAULT '09:00 PM',
  ALTER COLUMN new_patient_fee SET DEFAULT 500,
  ALTER COLUMN follow_up_fee SET DEFAULT 300,
  ALTER COLUMN verification_status SET DEFAULT 'unverified',
  ALTER COLUMN rating SET DEFAULT 0.00;

-- Reset any doctor rows that have never submitted a BMDC registration number to 'unverified'
UPDATE public.doctor_profiles
SET verification_status = 'unverified'
WHERE verification_status = 'pending'
  AND (bmdc_number IS NULL OR trim(bmdc_number) = '' OR bmdc_number = 'A-00000');

-- Create Supabase Storage bucket for doctor verification documents
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'doctor-verification-docs',
  'doctor-verification-docs',
  true,
  10485760,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
)
ON CONFLICT (id) DO NOTHING;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'storage'
      AND tablename = 'objects'
      AND policyname = 'Allow public read doctor verification docs'
  ) THEN
    CREATE POLICY "Allow public read doctor verification docs"
      ON storage.objects FOR SELECT
      TO anon, authenticated
      USING (bucket_id = 'doctor-verification-docs');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'storage'
      AND tablename = 'objects'
      AND policyname = 'Allow upload doctor verification docs'
  ) THEN
    CREATE POLICY "Allow upload doctor verification docs"
      ON storage.objects FOR INSERT
      TO anon, authenticated
      WITH CHECK (bucket_id = 'doctor-verification-docs');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'storage'
      AND tablename = 'objects'
      AND policyname = 'Allow update doctor verification docs'
  ) THEN
    CREATE POLICY "Allow update doctor verification docs"
      ON storage.objects FOR UPDATE
      TO anon, authenticated
      USING (bucket_id = 'doctor-verification-docs')
      WITH CHECK (bucket_id = 'doctor-verification-docs');
  END IF;
END $$;

