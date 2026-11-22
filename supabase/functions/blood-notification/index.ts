import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { getServiceClient, getPublicServiceClient } from "../_shared/db.ts";
import {
  sendBloodOfferReceivedEmail,
  sendUrgentBloodAlertToDonorEmail,
} from "../_shared/mailer.ts";
import { dispatchBloodPushNotification } from "../_shared/push.ts";
import { checkRateLimit } from "../_shared/ratelimit.ts";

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

interface DonorProfileRow {
  user_id: string;
  full_name: string;
  phone: string;
  district: string;
  area: string;
  blood_group: string;
  last_donation_date: string | null;
  last_donated_at: string | null;
  has_not_donated_before: boolean | null;
  willing_to_be_contacted: boolean | null;
}

/**
 * Parses flexible date strings (ISO-8601, dd/M/yyyy, dd MMM yyyy) to check 90-day cooldown.
 */
function tryParseFlexibleDate(raw: string | null | undefined): Date | null {
  if (!raw || !raw.trim()) return null;
  const text = raw.trim();
  const lower = text.toLowerCase();
  if (
    lower.includes("first") ||
    lower.includes("over 6 months") ||
    lower.includes("not specified")
  ) {
    return null;
  }

  // 1. Check dd/M/yyyy first so "5/11/2026" is parsed as 5 Nov 2026 (not US MM/DD/YYYY May 11)
  const slashParts = text.split("/");
  if (slashParts.length === 3) {
    const d = parseInt(slashParts[0], 10);
    const m = parseInt(slashParts[1], 10);
    const y = parseInt(slashParts[2], 10);
    if (!isNaN(d) && !isNaN(m) && !isNaN(y)) {
      return new Date(Date.UTC(y, m - 1, d));
    }
  }

  // 2. Standard ISO-8601 or "dd MMM yyyy"
  const iso = new Date(text);
  if (!isNaN(iso.getTime())) return iso;

  return null;
}

/**
 * Returns true if the donor has cleared the 90-day whole-blood recovery cooldown.
 */
function isDonorEligibleByCooldown(donor: DonorProfileRow): boolean {
  if (donor.has_not_donated_before === true) return true;
  const lastDate =
    tryParseFlexibleDate(donor.last_donated_at) ??
    tryParseFlexibleDate(donor.last_donation_date);
  if (!lastDate) return true;

  const diffMs = Date.now() - lastDate.getTime();
  if (diffMs < 0) return true;
  const daysSince = Math.floor(diffMs / (1000 * 60 * 60 * 24));
  return daysSince >= 90;
}

/**
 * Formats an ISO date string into a human-friendly date (e.g., "12 Nov 2026").
 */
function formatReadableDate(rawIso: string | null | undefined): string {
  if (!rawIso) return "Immediate / As soon as possible";
  const d = new Date(rawIso);
  if (isNaN(d.getTime())) return rawIso;
  return d.toLocaleDateString("en-GB", {
    day: "numeric",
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
    const action = typeof body.action === "string" ? body.action.trim() : "";

    const publicDb = getPublicServiceClient();
    const authDb = getServiceClient();

    // =========================================================================
    // FLOW 1: Blood Offer Alert to Requester (Push + Email)
    // =========================================================================
    if (action === "offer_submitted") {
      const offerId =
        typeof body.offer_id === "string" ? body.offer_id.trim() : "";
      const requestId =
        typeof body.request_id === "string" ? body.request_id.trim() : "";

      if (!offerId || !requestId) {
        return errorResponse("offer_id and request_id are required.", 400);
      }

      // Idempotency guard: prevent duplicate alerts for the same offer ID (24h window)
      const idempotency = await checkRateLimit(
        `blood_offer_mail:${offerId}`,
        1,
        86400,
      );
      if (!idempotency.allowed) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Notification already sent for this offer.",
        });
      }

      // 1. Fetch the blood request from public.blood_requests
      const { data: reqRow, error: reqErr } = await publicDb
        .from("blood_requests")
        .select("*")
        .eq("id", requestId)
        .maybeSingle();

      if (reqErr) {
        console.error("Failed to query blood_requests:", reqErr.message);
      }

      const creatorUserId: string | null =
        reqRow?.creator_user_id || body.creator_user_id || null;

      if (!creatorUserId || creatorUserId === "default_user") {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Request has no registered creator user ID.",
        });
      }

      // 2. Fetch the donation offer from public.donation_offers
      const { data: offerRow, error: offerErr } = await publicDb
        .from("donation_offers")
        .select("*")
        .eq("id", offerId)
        .maybeSingle();

      if (offerErr) {
        console.error("Failed to query donation_offers:", offerErr.message);
      }

      // Guard against self-offer notifications
      const donorUserId = offerRow?.donor_user_id || body.donor_user_id || null;
      if (donorUserId && donorUserId === creatorUserId) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Donor and requester are the same user.",
        });
      }

      const donorName =
        offerRow?.donor_name || body.donor_name || "Voluntary Donor";
      const donorBloodGroup =
        offerRow?.donor_blood_group ||
        reqRow?.blood_group ||
        body.donor_blood_group ||
        "O+";
      const hospitalName =
        reqRow?.hospital_name || body.hospital_name || "Designated Hospital";

      // 3. Dispatch Real-Time + FCM Push Notification to Requester
      const pushResult = await dispatchBloodPushNotification({
        userId: creatorUserId,
        type: "offer_submitted",
        title: `🩸 নতুন রক্তদানের অফার এসেছে (${donorBloodGroup})!`,
        body: `${donorName} আপনার ${hospitalName}-এর রক্তের রিকোয়েস্টে অফার পাঠিয়েছেন। নাম্বার আনলক করতে ট্যাপ করুন।`,
        requestId,
        offerId,
      });

      // 4. Look up requester's email in custom_auth.app_users
      const { data: requesterUser, error: userErr } = await authDb
        .from("app_users")
        .select("id, full_name, email, account_status")
        .eq("id", creatorUserId)
        .maybeSingle();

      if (
        userErr ||
        !requesterUser ||
        !requesterUser.email ||
        requesterUser.account_status !== "active"
      ) {
        return jsonResponse({
          success: true,
          push_sent: pushResult.realtimePersisted,
          email_sent: false,
          reason: "Requester email not found or inactive; push notification recorded.",
        });
      }

      const mailResult = await sendBloodOfferReceivedEmail({
        toEmail: requesterUser.email,
        requesterName:
          reqRow?.contact_name || requesterUser.full_name || "Caregiver",
        donorName,
        donorBloodGroup,
        patientBloodGroup:
          reqRow?.blood_group || body.blood_group || donorBloodGroup,
        componentType:
          reqRow?.component_type || body.component_type || "Whole Blood",
        unitsRequested: Number(
          reqRow?.units_requested ?? body.units_requested ?? 1,
        ),
        requiredTime:
          reqRow?.required_time || body.required_time || "Immediate",
        hospitalName,
        district: reqRow?.district || body.district || "Dhaka",
        area: reqRow?.area || body.area || "",
        patientCondition:
          reqRow?.patient_condition ||
          body.patient_condition ||
          "General Transfusion",
        preferredArrivalTime:
          offerRow?.preferred_arrival_time ??
          body.preferred_arrival_time ??
          null,
        coordinationMessage:
          offerRow?.coordination_message ?? body.coordination_message ?? null,
      });

      return jsonResponse({
        success: true,
        push_sent: pushResult.realtimePersisted,
        fcm_delivered: pushResult.fcmDelivered,
        email_sent: mailResult.success,
      });
    }

    // =========================================================================
    // FLOW 2: Offer Accepted Alert to Donor (Push Notification)
    // =========================================================================
    if (action === "offer_accepted") {
      const offerId =
        typeof body.offer_id === "string" ? body.offer_id.trim() : "";
      const requestId =
        typeof body.request_id === "string" ? body.request_id.trim() : "";

      if (!offerId || !requestId) {
        return errorResponse("offer_id and request_id are required.", 400);
      }

      const idempotency = await checkRateLimit(
        `blood_offer_accepted:${offerId}`,
        1,
        86400,
      );
      if (!idempotency.allowed) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Accept notification already sent for this offer.",
        });
      }

      const { data: offerRow } = await publicDb
        .from("donation_offers")
        .select("*")
        .eq("id", offerId)
        .maybeSingle();

      const { data: reqRow } = await publicDb
        .from("blood_requests")
        .select("*")
        .eq("id", requestId)
        .maybeSingle();

      const donorUserId: string | null =
        offerRow?.donor_user_id || body.donor_user_id || null;

      if (!donorUserId || donorUserId === "default_user") {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Offer has no registered donor user ID.",
        });
      }

      const requesterName =
        reqRow?.contact_name || body.contact_name || "রোগীর স্বজন";
      const hospitalName =
        reqRow?.hospital_name || body.hospital_name || "হাসপাতাল";

      const pushResult = await dispatchBloodPushNotification({
        userId: donorUserId,
        type: "offer_accepted",
        title: "🤝 আপনার রক্তদানের অফার গৃহীত হয়েছে!",
        body: `${requesterName} (${hospitalName}) আপনার রক্তদানের অফার গ্রহণ করেছেন। এখন উভয়ের ফোন নাম্বার আনলক হয়েছে!`,
        requestId,
        offerId,
      });

      return jsonResponse({
        success: true,
        push_sent: pushResult.realtimePersisted,
        fcm_attempted: pushResult.fcmAttempted,
        fcm_delivered: pushResult.fcmDelivered,
        stale_tokens_removed: pushResult.staleTokensRemoved,
      });
    }

    // =========================================================================
    // FLOW 3: Live Tracking Progress Alert to Requester (Push Notification)
    // =========================================================================
    if (action === "offer_progress_updated") {
      const offerId =
        typeof body.offer_id === "string" ? body.offer_id.trim() : "";
      const requestId =
        typeof body.request_id === "string" ? body.request_id.trim() : "";
      const progress =
        typeof body.progress === "string" ? body.progress.trim() : "";

      if (!offerId || !requestId || !progress) {
        return errorResponse(
          "offer_id, request_id, and progress are required.",
          400,
        );
      }

      const stageKey = `blood_offer_stage:${offerId}:${progress}`;
      const idempotency = await checkRateLimit(stageKey, 1, 86400);
      if (!idempotency.allowed) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Stage notification already sent.",
        });
      }

      const { data: reqRow } = await publicDb
        .from("blood_requests")
        .select("*")
        .eq("id", requestId)
        .maybeSingle();

      const { data: offerRow } = await publicDb
        .from("donation_offers")
        .select("*")
        .eq("id", offerId)
        .maybeSingle();

      const creatorUserId: string | null =
        reqRow?.creator_user_id || body.creator_user_id || null;

      if (!creatorUserId || creatorUserId === "default_user") {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Request has no registered creator user ID.",
        });
      }

      const donorName =
        offerRow?.donor_name || body.donor_name || "রক্তদাতা";
      const donorBloodGroup =
        offerRow?.donor_blood_group ||
        reqRow?.blood_group ||
        body.donor_blood_group ||
        "";
      const hospitalName =
        reqRow?.hospital_name || body.hospital_name || "হাসপাতাল";

      let title = "";
      let messageBody = "";

      if (progress === "onTheWay") {
        title = "🚑 রক্তদাতা রওনা দিয়েছেন (On the Way)!";
        messageBody = `রক্তদাতা ${donorName} (${donorBloodGroup}) ${hospitalName}-এর উদ্দেশ্যে রওনা দিয়েছেন।`;
      } else if (progress === "arrivedAtHospital") {
        title = "🏥 রক্তদাতা হাসপাতালে পৌঁছেছেন!";
        messageBody = `রক্তদাতা ${donorName} ${hospitalName}-এ পৌঁছেছেন। সরাসরি যোগাযোগ করে রক্তদান সম্পন্ন করুন।`;
      } else if (progress === "donationStarted") {
        title = "🩸 রক্তদান প্রক্রিয়া শুরু হয়েছে!";
        messageBody = `${hospitalName}-এ রক্তদাতা ${donorName}-এর রক্তদান প্রক্রিয়া শুরু হয়েছে।`;
      } else if (progress === "donationReportedComplete") {
        title = "✅ রক্তদাতা রক্তদান সম্পন্ন করেছেন!";
        messageBody = `${donorName} রক্তদান সম্পন্ন হিসেবে মার্ক করেছেন। রক্ত বুঝে পেলে অ্যাপে 'Confirm Blood Received' ট্যাপ করুন।`;
      } else {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: `Progress stage '${progress}' does not trigger push notification.`,
        });
      }

      const pushResult = await dispatchBloodPushNotification({
        userId: creatorUserId,
        type: "offer_progress_updated",
        title,
        body: messageBody,
        requestId,
        offerId,
      });

      return jsonResponse({
        success: true,
        push_sent: pushResult.realtimePersisted,
        fcm_attempted: pushResult.fcmAttempted,
        fcm_delivered: pushResult.fcmDelivered,
        stale_tokens_removed: pushResult.staleTokensRemoved,
      });
    }

    // =========================================================================
    // FLOW 4: Blood Receipt Confirmed & Digital Certificate Alert to Donor
    // =========================================================================
    if (action === "receipt_confirmed") {
      const requestId =
        typeof body.request_id === "string" ? body.request_id.trim() : "";
      const offerId =
        typeof body.offer_id === "string" ? body.offer_id.trim() : "";

      if (!requestId) {
        return errorResponse("request_id is required.", 400);
      }

      const idempotency = await checkRateLimit(
        `blood_receipt_confirmed:${requestId}:${offerId || "default"}`,
        1,
        86400,
      );
      if (!idempotency.allowed) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Receipt confirmation notification already sent.",
        });
      }

      const { data: reqRow } = await publicDb
        .from("blood_requests")
        .select("*")
        .eq("id", requestId)
        .maybeSingle();

      let donorUserId: string | null = body.donor_user_id || null;
      if (!donorUserId && offerId) {
        const { data: offerRow } = await publicDb
          .from("donation_offers")
          .select("donor_user_id")
          .eq("id", offerId)
          .maybeSingle();
        donorUserId = offerRow?.donor_user_id || null;
      }

      if (!donorUserId || donorUserId === "default_user") {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "No registered donor user ID found for certificate alert.",
        });
      }

      const hospitalName =
        reqRow?.hospital_name || body.hospital_name || "হাসপাতাল";

      const pushResult = await dispatchBloodPushNotification({
        userId: donorUserId,
        type: "receipt_confirmed",
        title: "🏅 অসংখ্য ধন্যবাদ! ডিজিটাল সার্টিফিকেট প্রস্তুত",
        body: `${hospitalName}-এ আপনার মহৎ রক্তদান সফলভাবে সম্পন্ন হয়েছে। আপনার ভেরিফাইড ডিজিটাল সার্টিফিকেট ও ৯০ দিনের রিকভারি ট্র্যাকার চালু হয়েছে।`,
        requestId,
        offerId: offerId || null,
      });

      return jsonResponse({
        success: true,
        push_sent: pushResult.realtimePersisted,
        fcm_attempted: pushResult.fcmAttempted,
        fcm_delivered: pushResult.fcmDelivered,
        stale_tokens_removed: pushResult.staleTokensRemoved,
      });
    }

    // =========================================================================
    // FLOW 5: Urgent Blood Request Alert to Eligible Voluntary Donors (Push + Email)
    // =========================================================================
    if (action === "urgent_request_created") {
      const requestId =
        typeof body.request_id === "string" ? body.request_id.trim() : "";
      if (!requestId) {
        return errorResponse("request_id is required.", 400);
      }

      // 1. Fetch the blood request from public.blood_requests
      const { data: reqRow, error: reqErr } = await publicDb
        .from("blood_requests")
        .select("*")
        .eq("id", requestId)
        .maybeSingle();

      if (reqErr) {
        console.error("Failed to fetch blood request:", reqErr.message);
      }

      const urgency = String(
        reqRow?.urgency || body.urgency || "",
      ).toLowerCase();
      const status = String(
        reqRow?.status || body.status || "active",
      ).toLowerCase();

      // Only notify donors for active URGENT requests
      if (urgency !== "urgent" || status !== "active") {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Only active urgent blood requests trigger donor alerts.",
        });
      }

      // Broadcast idempotency per request ID (24h window)
      const broadcastLimit = await checkRateLimit(
        `urgent_req_broadcast:${requestId}`,
        1,
        86400,
      );
      if (!broadcastLimit.allowed) {
        return jsonResponse({
          success: true,
          skipped: true,
          reason: "Urgent donor broadcast already executed for this request.",
        });
      }

      const bloodGroup = String(
        reqRow?.blood_group || body.blood_group || "",
      ).trim();
      const district = String(reqRow?.district || body.district || "").trim();
      const creatorUserId = String(
        reqRow?.creator_user_id || body.creator_user_id || "",
      ).trim();

      if (!bloodGroup || !district) {
        return errorResponse(
          "Blood group and district are required for urgent donor matching.",
          400,
        );
      }

      // 2. Query candidate donors with exact blood group & willingness enabled
      const { data: donorRows, error: donorErr } = await publicDb
        .from("donor_profiles")
        .select(
          "user_id, full_name, phone, district, area, blood_group, last_donation_date, last_donated_at, has_not_donated_before, willing_to_be_contacted",
        )
        .eq("blood_group", bloodGroup)
        .eq("willing_to_be_contacted", true);

      if (donorErr) {
        console.error("Failed to query donor_profiles:", donorErr.message);
        return errorResponse("Failed to query eligible donors.", 500);
      }

      const candidates = (donorRows || []) as DonorProfileRow[];

      // 3. Apply the 5-stage Smart Filtering criteria:
      //    (1) Exact blood group match
      //    (2) Same district match (case-insensitive)
      //    (3) Not the requester themselves
      //    (4) 90-day medical recovery cooldown cleared
      //    (5) willing_to_be_contacted === true
      const eligibleDonors = candidates.filter((d) => {
        if (!d.user_id || d.user_id === "default_user") return false;
        if (creatorUserId && d.user_id === creatorUserId) return false;
        if (d.willing_to_be_contacted !== true) return false;
        if (d.blood_group.trim().toUpperCase() !== bloodGroup.toUpperCase()) {
          return false;
        }
        if (d.district.trim().toLowerCase() !== district.toLowerCase()) {
          return false;
        }
        return isDonorEligibleByCooldown(d);
      });

      if (eligibleDonors.length === 0) {
        return jsonResponse({
          success: true,
          eligible_donors: 0,
          pushes_sent: 0,
          emails_sent: 0,
        });
      }

      // Cap batch size at 15 donors per request to respect SMTP limits
      const cappedDonors = eligibleDonors.slice(0, 15);
      const userIds = cappedDonors.map((d) => d.user_id);

      // 4. Resolve donor emails from custom_auth.app_users
      const { data: userRows, error: usersErr } = await authDb
        .from("app_users")
        .select("id, full_name, email, account_status")
        .in("id", userIds);

      if (usersErr) {
        console.error("Failed to fetch donor user emails:", usersErr.message);
        return errorResponse("Failed to lookup donor user accounts.", 500);
      }

      const emailByUserId = new Map<
        string,
        { email: string; fullName: string }
      >();
      for (const u of userRows || []) {
        if (u.id && u.email && u.account_status === "active") {
          emailByUserId.set(u.id, {
            email: u.email,
            fullName: u.full_name || "Voluntary Donor",
          });
        }
      }

      const hospitalName =
        reqRow?.hospital_name || body.hospital_name || "Designated Hospital";
      const area = reqRow?.area || body.area || "";
      const componentType =
        reqRow?.component_type || body.component_type || "Whole Blood";
      const patientCondition =
        reqRow?.patient_condition ||
        body.patient_condition ||
        "Emergency Transfusion";
      const unitsRequested = Number(
        reqRow?.units_requested ?? body.units_requested ?? 1,
      );
      const requiredDateText = formatReadableDate(
        reqRow?.required_date || body.required_date,
      );
      const requiredTime =
        reqRow?.required_time || body.required_time || "Immediate";
      const contactName =
        reqRow?.contact_name || body.contact_name || "Patient Attendant";
      const relationshipToPatient =
        reqRow?.relationship_to_patient ?? body.relationship_to_patient ?? null;

      let pushesSent = 0;
      let emailsSent = 0;

      // 5. Check 48-hour rate limit per donor & dispatch Push + Email alert
      for (const donor of cappedDonors) {
        const userAccount = emailByUserId.get(donor.user_id);
        if (!userAccount) continue;

        // 48-hour cooldown per donor so no donor receives more than 1 urgent alert per 48 hours
        const donorRate = await checkRateLimit(
          `donor_urgent_alert:${donor.user_id}`,
          1,
          48 * 3600,
        );
        if (!donorRate.allowed) {
          continue;
        }

        const pushRes = await dispatchBloodPushNotification({
          userId: donor.user_id,
          type: "urgent_request_created",
          title: `🚨 জরুরি ${bloodGroup} রক্তের প্রয়োজন (${district})!`,
          body: `${hospitalName} (${area}, ${district})-এ একজন মুমূর্ষু রোগীর জরুরি ${unitsRequested} ব্যাগ ${bloodGroup} রক্ত প্রয়োজন।`,
          requestId,
        });
        if (pushRes.realtimePersisted) {
          pushesSent++;
        }

        const sendRes = await sendUrgentBloodAlertToDonorEmail({
          toEmail: userAccount.email,
          donorName: donor.full_name || userAccount.fullName,
          bloodGroup,
          componentType,
          unitsRequested,
          patientCondition,
          hospitalName,
          district,
          area,
          requiredDateText,
          requiredTime,
          contactName,
          relationshipToPatient,
        });

        if (sendRes.success) {
          emailsSent++;
        }
      }

      return jsonResponse({
        success: true,
        eligible_donors: eligibleDonors.length,
        pushes_sent: pushesSent,
        emails_sent: emailsSent,
      });
    }

    return errorResponse(`Unsupported action: ${action}`, 400);
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : String(err);
    console.error("blood-notification error:", msg);
    return errorResponse("Internal server error.", 500);
  }
});
