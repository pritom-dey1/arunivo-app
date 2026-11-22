-- Migration: Enforce at the database level that only BMDC-verified doctors
-- (or the Arunivo Admin Editorial Board) can publish doctor-authored community posts.

CREATE OR REPLACE FUNCTION public.enforce_verified_doctor_post()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  -- Always allow posts authored by the Arunivo Web Admin Editorial Desk
  IF NEW.author_id = 'admin_editorial_board' OR NEW.author_id LIKE 'admin_%' THEN
    RETURN NEW;
  END IF;

  -- Require BMDC admin verification before any doctor can insert a post
  IF NEW.author_is_doctor = true THEN
    IF NOT EXISTS (
      SELECT 1
      FROM public.doctor_profiles dp
      WHERE dp.user_id = NEW.author_id
        AND dp.verification_status = 'verified'
    ) THEN
      RAISE EXCEPTION 'Only BMDC-verified doctors can publish community posts.'
        USING ERRCODE = '42501';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_enforce_verified_doctor_post ON public.community_posts;
CREATE TRIGGER trg_enforce_verified_doctor_post
  BEFORE INSERT ON public.community_posts
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_verified_doctor_post();

