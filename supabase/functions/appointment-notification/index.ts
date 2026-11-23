import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { getPublicServiceClient } from "../_shared/db.ts";
import { dispatchBloodPushNotification } from "../_shared/push.ts";

function jsonResponse(data: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function errorResponse(message: string, status = 400): Response {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function formatDhakaDate(rawIso: string | null | undefined): string {
  if (!rawIso) return "Upcoming";
  const d = new Date(rawIso);
  if (isNaN(d.getTime())) return rawIso;
  return d.toLocaleDateString("en-GB", {
    timeZone: "Asia/Dhaka",
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
}

Deno.serve(async (req: Request) => {
  const corsResp = handleCors(req);
  if (corsResp) return corsResp;

  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const body = await req.json();
    const appointmentId =
      typeof body.appointment_id === "string" ? body.appointment_id.trim() : "";

    if (!appointmentId) {
      return errorResponse("Missing appointment_id", 400);
    }

    const publicDb = getPublicServiceClient();

    // 1. Load authoritative appointment record (fallback to request body if not yet replicated)
    const { data: aptRow } = await publicDb
      .from("appointments")
      .select(
        "id, patient_user_id, patient_name, doctor_user_id, appointment_date, time_slot",
      )
      .eq("id", appointmentId)
      .maybeSingle();

    const doctorUserId =
      (aptRow?.doctor_user_id as string | undefined) ??
      (typeof body.doctor_user_id === "string" ? body.doctor_user_id.trim() : "");
    const patientUserId =
      (aptRow?.patient_user_id as string | undefined) ??
      (typeof body.patient_user_id === "string"
        ? body.patient_user_id.trim()
        : "");
    const patientName =
      (aptRow?.patient_name as string | undefined) ??
      (typeof body.patient_name === "string" ? body.patient_name.trim() : "A patient");
    const appointmentDate =
      (aptRow?.appointment_date as string | undefined) ??
      (typeof body.appointment_date === "string" ? body.appointment_date : null);
    const timeSlot =
      (aptRow?.time_slot as string | undefined) ??
      (typeof body.time_slot === "string" ? body.time_slot.trim() : "Scheduled");

    if (
      !doctorUserId ||
      doctorUserId === "default_doctor" ||
      doctorUserId === patientUserId
    ) {
      return jsonResponse({
        ok: true,
        skipped: "invalid_or_self_doctor_target",
      });
    }

    // 2. Respect the doctor's persisted alert preferences in doctor_profiles
    const { data: docPrefs } = await publicDb
      .from("doctor_profiles")
      .select("notify_new_bookings, notify_sound_vibration")
      .eq("user_id", doctorUserId)
      .maybeSingle();

    const bookingAlertsEnabled = docPrefs?.notify_new_bookings !== false;
    const soundAndVibrationEnabled = docPrefs?.notify_sound_vibration !== false;

    if (!bookingAlertsEnabled) {
      return jsonResponse({
        ok: true,
        skipped: "doctor_muted_booking_alerts",
      });
    }

    const dateLabel = formatDhakaDate(appointmentDate);
    const safePatientName = patientName.trim().length > 0
      ? patientName.trim()
      : "A patient";

    // 3. Dispatch idempotent realtime row + native FCM HTTP v1 background/terminated OS push
    const dispatchResult = await dispatchBloodPushNotification({
      notificationId: `NOTIF-APT-${appointmentId}`,
      userId: doctorUserId,
      type: "new_appointment_booking",
      title: "New Patient Booking",
      body: `${safePatientName} booked an appointment on ${dateLabel} (${timeSlot}).`,
      requestId: appointmentId,
      offerId: null,
      soundAndVibration: soundAndVibrationEnabled,
      androidChannelId: soundAndVibrationEnabled
        ? "arunivo_appointment_channel"
        : "arunivo_appointment_silent_channel",
    });

    return jsonResponse({
      ok: true,
      sound_and_vibration: soundAndVibrationEnabled,
      ...dispatchResult,
    });
  } catch (err) {
    console.error("appointment-notification error:", err);
    return errorResponse("Internal server error", 500);
  }
});
