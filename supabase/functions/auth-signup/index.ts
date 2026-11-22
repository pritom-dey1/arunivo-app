import { corsHeaders, handleCors } from "../_shared/cors.ts";
import { getServiceClient, getPublicServiceClient } from "../_shared/db.ts";
import {
  hashPassword,
  generateSixDigitOtp,
  computeOtpDigest,
} from "../_shared/crypto.ts";
import {
  normalizeEmail,
  normalizeBangladeshPhone,
  isValidEmail,
  isValidBangladeshPhone,
  validatePasswordPolicy,
  maskEmail,
  getHmacSecret,
} from "../_shared/auth.ts";
import { checkRateLimit, extractClientIp } from "../_shared/ratelimit.ts";
import { logAuditEvent } from "../_shared/audit.ts";
import { sendVerificationEmail } from "../_shared/mailer.ts";

Deno.serve(async (req: Request) => {
  const corsResponse = handleCors(req);
  if (corsResponse) return corsResponse;

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  const clientIp = extractClientIp(req);

  try {
    const body = await req.json();
    const fullName = typeof body.full_name === "string" ? body.full_name.trim() : "";
    const rawEmail = typeof body.email === "string" ? body.email.trim() : "";
    const rawPhone = typeof body.phone === "string" ? body.phone.trim() : "";
    const password = typeof body.password === "string" ? body.password : "";
    const role = body.role === "doctor" ? "doctor" : body.role === "patient" ? "patient" : null;
    const termsAccepted = body.terms_accepted === true;

    // 1. Validation
    if (fullName.length < 2 || fullName.length > 100) {
      return new Response(
        JSON.stringify({ error: "Full name must be between 2 and 100 characters." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (!isValidEmail(rawEmail)) {
      return new Response(
        JSON.stringify({ error: "Please enter a valid email address." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }
    const email = normalizeEmail(rawEmail);

    const phone = normalizeBangladeshPhone(rawPhone);
    if (!isValidBangladeshPhone(phone)) {
      return new Response(
        JSON.stringify({
          error: "Please enter a valid Bangladesh mobile number (+8801XXXXXXXXX).",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (!role) {
      return new Response(
        JSON.stringify({ error: "Please select a valid role (patient or doctor)." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (!termsAccepted) {
      return new Response(
        JSON.stringify({ error: "You must accept the Terms of Service to create an account." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const passwordValidation = validatePasswordPolicy(password);
    if (!passwordValidation.valid) {
      return new Response(
        JSON.stringify({ error: passwordValidation.message }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 2. Persistent Rate Limiting (per IP and per email)
    const ipLimit = await checkRateLimit(`ip:${clientIp}:signup`, 10, 900); // 10 signups per 15 min
    if (!ipLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many signup requests from this connection. Please try again later.",
          retry_after_seconds: ipLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const emailLimit = await checkRateLimit(`email:${email}:signup`, 5, 3600); // 5 per hour
    if (!emailLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many attempts for this email address. Please try again later.",
          retry_after_seconds: emailLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const db = getServiceClient();

    // 3. Check for existing account(s) by email or phone
    const { data: existingUsers, error: lookupError } = await db
      .from("app_users")
      .select("id, email, phone, role, account_status, doctor_approval_status")
      .or(`email.eq.${email},phone.eq.${phone}`);

    if (lookupError) {
      console.error("User lookup error:", lookupError);
      return new Response(
        JSON.stringify({ error: "Failed to verify account availability. Please try again." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const matchedUsers = existingUsers ?? [];
    const activeEmailMatch = matchedUsers.find(
      (u) => u.email === email && u.account_status !== "pending",
    );
    if (activeEmailMatch) {
      await logAuditEvent(req, "signup_rejected_active_exists", {
        userId: activeEmailMatch.id,
        metadata: { email_matched: true },
      });
      return new Response(
        JSON.stringify({
          error: "An account with this email address already exists. Please sign in.",
        }),
        { status: 409, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const activePhoneMatch = matchedUsers.find(
      (u) => u.phone === phone && u.account_status !== "pending",
    );
    if (activePhoneMatch) {
      await logAuditEvent(req, "signup_rejected_active_phone_exists", {
        userId: activePhoneMatch.id,
        metadata: { phone_matched: true },
      });
      return new Response(
        JSON.stringify({
          error: "This mobile number is already registered with another account.",
        }),
        { status: 409, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const pendingByEmail = matchedUsers.find((u) => u.email === email);
    const pendingByPhone = matchedUsers.find((u) => u.phone === phone);

    // If two separate unverified pending rows matched email and phone, remove the stale phone row
    if (pendingByEmail && pendingByPhone && pendingByEmail.id !== pendingByPhone.id) {
      await db.from("app_users").delete().eq("id", pendingByPhone.id);
    }

    const existingUser = pendingByEmail ?? pendingByPhone ?? null;
    let targetUserId: string;

    if (existingUser) {
      // Pending (unverified) account exists: safe continuation
      const newHash = await hashPassword(password);
      targetUserId = existingUser.id;

      const { error: updateError } = await db
        .from("app_users")
        .update({
          full_name: fullName,
          email,
          phone,
          password_hash: newHash,
          role,
          doctor_approval_status: role === "doctor" ? "pending" : null,
          terms_accepted_at: new Date().toISOString(),
          password_changed_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
        })
        .eq("id", targetUserId);

      if (updateError) {
        console.error("Pending user update error:", updateError);
        return new Response(
          JSON.stringify({ error: "Failed to update pending registration. Please try again." }),
          { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // Invalidate old challenges
      await db
        .from("signup_verification_challenges")
        .update({ invalidated_at: new Date().toISOString() })
        .eq("user_id", targetUserId)
        .is("consumed_at", null)
        .is("invalidated_at", null);
    } else {
      // New account creation
      const passwordHash = await hashPassword(password);
      const { data: createdUser, error: insertError } = await db
        .from("app_users")
        .insert({
          full_name: fullName,
          email,
          phone,
          password_hash: passwordHash,
          role,
          account_status: "pending",
          doctor_approval_status: role === "doctor" ? "pending" : null,
          terms_version: "1.0",
          privacy_policy_version: "1.0",
          terms_accepted_at: new Date().toISOString(),
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString(),
        })
        .select("id")
        .single();

      if (insertError || !createdUser) {
        console.error("User insert error:", insertError);
        return new Response(
          JSON.stringify({ error: "Failed to create account. Please try again." }),
          { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      targetUserId = createdUser.id;
    }

    // 3b. If user registered as a doctor, seed an unverified doctor_profiles row so the mandatory verification modal opens on Doctor Dashboard
    if (role === "doctor") {
      try {
        const publicDb = getPublicServiceClient();
        const displayDoctorName = fullName.toLowerCase().startsWith("dr.")
          ? fullName
          : `Dr. ${fullName}`;
        await publicDb.from("doctor_profiles").upsert(
          {
            user_id: targetUserId,
            full_name: displayDoctorName,
            bmdc_number: "",
            specialty: "General Medicine",
            degrees: "MBBS",
            designation: "Consultant Physician",
            chamber_hospital: "Not Configured Yet",
            chamber_area: "Dhaka",
            verification_status: "unverified",
            verification_docs: [],
            updated_at: new Date().toISOString(),
          },
          { onConflict: "user_id" },
        );
      } catch (docErr) {
        console.warn("Could not seed initial doctor_profiles row:", docErr);
      }
    }

    // 4. Generate 6-digit OTP and Challenge
    const otpCode = generateSixDigitOtp();
    const challengeId = crypto.randomUUID();
    const purpose = "signup_email_verification";
    const hmacSecret = getHmacSecret();
    const otpDigest = await computeOtpDigest(challengeId, purpose, otpCode, hmacSecret);
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000).toISOString(); // 10 minutes

    const { error: challengeError } = await db
      .from("signup_verification_challenges")
      .insert({
        id: challengeId,
        user_id: targetUserId,
        purpose,
        otp_digest: otpDigest,
        failed_attempts: 0,
        expires_at: expiresAt,
        created_at: new Date().toISOString(),
      });

    if (challengeError) {
      console.error("Challenge insert error:", challengeError);
      return new Response(
        JSON.stringify({ error: "Failed to initialize verification. Please try again." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 5. Send verification email via Gmail SMTP (port 465, TLS)
    const mailResult = await sendVerificationEmail(email, otpCode);

    await logAuditEvent(req, "signup_challenge_created", {
      userId: targetUserId,
      metadata: {
        role,
        email_sent: mailResult.success,
        mail_error: mailResult.error,
      },
    });

    if (!mailResult.success) {
      return new Response(
        JSON.stringify({
          success: true,
          email_delivery_failed: true,
          message: "Account created, but verification email delivery encountered an issue.",
          user_id: targetUserId,
          email_masked: maskEmail(email),
          resend_cooldown_seconds: 60,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: "Verification code sent to your email.",
        user_id: targetUserId,
        email_masked: maskEmail(email),
        resend_cooldown_seconds: 60,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Signup handler error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred during signup." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
