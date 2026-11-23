-- Migration: Add doctor notification preferences & real-time booking alert trigger

ALTER TABLE public.doctor_profiles
  ADD COLUMN IF NOT EXISTS notify_new_bookings boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS notify_sound_vibration boolean NOT NULL DEFAULT true;

-- Trigger function: automatically dispatch a real-time booking notification
-- to the doctor when a patient books a new appointment, honoring notify_new_bookings.
CREATE OR REPLACE FUNCTION public.notify_doctor_on_new_appointment()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_alerts_enabled boolean;
  v_date_label text;
BEGIN
  IF NEW.doctor_user_id IS NULL
     OR trim(NEW.doctor_user_id) = ''
     OR NEW.doctor_user_id = 'default_doctor'
     OR NEW.doctor_user_id = NEW.patient_user_id THEN
    RETURN NEW;
  END IF;

  SELECT dp.notify_new_bookings
    INTO v_alerts_enabled
    FROM public.doctor_profiles dp
   WHERE dp.user_id = NEW.doctor_user_id;

  IF v_alerts_enabled IS FALSE THEN
    RETURN NEW;
  END IF;

  v_date_label := to_char(NEW.appointment_date AT TIME ZONE 'Asia/Dhaka', 'DD Mon YYYY');

  INSERT INTO public.user_notifications (
    id,
    user_id,
    type,
    title,
    body,
    request_id,
    offer_id,
    is_read,
    created_at
  )
  VALUES (
    'NOTIF-APT-' || NEW.id,
    NEW.doctor_user_id,
    'new_appointment_booking',
    'New Patient Booking',
    coalesce(nullif(trim(NEW.patient_name), ''), 'A patient')
      || ' booked an appointment on '
      || v_date_label
      || ' (' || coalesce(NEW.time_slot, 'Scheduled') || ').',
    NEW.id,
    NULL,
    false,
    now()
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_trigger
    WHERE tgname = 'trg_notify_doctor_on_new_appointment'
  ) THEN
    CREATE TRIGGER trg_notify_doctor_on_new_appointment
      AFTER INSERT ON public.appointments
      FOR EACH ROW
      EXECUTE FUNCTION public.notify_doctor_on_new_appointment();
  END IF;
END;
$$;
