-- Migration: Expose doctor email & phone on public.doctor_profiles for Admin Verification review
-- Backfills from custom_auth.app_users and keeps synced automatically via trigger.

ALTER TABLE public.doctor_profiles
  ADD COLUMN IF NOT EXISTS email text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS phone text NOT NULL DEFAULT '';

UPDATE public.doctor_profiles dp
SET
  email = COALESCE(u.email, dp.email),
  phone = COALESCE(u.phone, dp.phone)
FROM custom_auth.app_users u
WHERE dp.user_id = u.id::text;

CREATE OR REPLACE FUNCTION public.sync_doctor_contact_from_auth()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, custom_auth, pg_temp
AS $$
DECLARE
  v_email text;
  v_phone text;
BEGIN
  IF (NEW.email IS NULL OR trim(NEW.email) = '' OR NEW.phone IS NULL OR trim(NEW.phone) = '') THEN
    SELECT u.email, u.phone
    INTO v_email, v_phone
    FROM custom_auth.app_users u
    WHERE u.id::text = NEW.user_id
    LIMIT 1;

    IF v_email IS NOT NULL AND (NEW.email IS NULL OR trim(NEW.email) = '') THEN
      NEW.email := v_email;
    END IF;
    IF v_phone IS NOT NULL AND (NEW.phone IS NULL OR trim(NEW.phone) = '') THEN
      NEW.phone := v_phone;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_sync_doctor_contact_from_auth ON public.doctor_profiles;
CREATE TRIGGER trg_sync_doctor_contact_from_auth
  BEFORE INSERT OR UPDATE ON public.doctor_profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_doctor_contact_from_auth();

