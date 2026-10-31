import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import {
  hashPassword,
  generateSixDigitOtp,
  computeOtpDigest,
  verifyOtpDigest,
  generateOpaqueToken,
  hashToken,
} from "./_shared/crypto.ts";
import {
  normalizeEmail,
  isValidEmail,
  validatePasswordPolicy,
  maskEmail,
  getHmacSecret,
} from "./_shared/auth.ts";
import { checkRateLimit, extractClientIp } from "./_shared/ratelimit.ts";
import { logAuditEvent } from "./_shared/audit.ts";
import { sendPasswordResetEmail } from "./_shared/mailer.ts";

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
    const action = typeof body.action === "string" ? body.action.trim() : "send_otp";
    const rawEmail = typeof body.email === "string" ? body.email.trim() : "";

    if (!isValidEmail(rawEmail)) {
      return new Response(
        JSON.stringify({ error: "Please enter a valid email address." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const email = normalizeEmail(rawEmail);
    const db = getServiceClient();

    // =========================================================================
    // STEP 1: SEND / RESEND RECOVERY OTP TO EMAIL
    // =========================================================================
    if (action === "send_otp") {
      const ipLimit = await checkRateLimit(`ip:${clientIp}:forgot_password`, 10, 900);
      if (!ipLimit.allowed) {
        return new Response(
          JSON.stringify({
            error: "Too many recovery requests from this connection. Please try again later.",
            retry_after_seconds: ipLimit.retryAfterSeconds,
          }),
          { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const emailLimit = await checkRateLimit(`email:${email}:forgot_password`, 5, 3600);
      if (!emailLimit.allowed) {
        return new Response(
          JSON.stringify({
            error: "Too many OTP requests for this email. Please wait before trying again.",
            retry_after_seconds: emailLimit.retryAfterSeconds,
          }),
          { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const { data: user } = await db
        .from("app_users")
        .select("id, email, account_status")
        .eq("email", email)
        .maybeSingle();

      if (!user) {
        await logAuditEvent(req, "password_reset_unknown_email", {
          metadata: { email },
        });
        return new Response(
          JSON.stringify({ error: "No account found with this email address." }),
          { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      if (user.account_status === "suspended") {
        return new Response(
          JSON.stringify({ error: "This account has been suspended. Please contact support." }),
          { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // Check 60-second cooldown on most recent challenge
      const { data: latestChallenge } = await db
        .from("password_reset_challenges")
        .select("created_at")
        .eq("user_id", user.id)
        .order("created_at", { ascending: false })
        .limit(1)
        .maybeSingle();

      if (latestChallenge) {
        const elapsedSeconds =
          (Date.now() - new Date(latestChallenge.created_at).getTime()) / 1000;
        if (elapsedSeconds < 60) {
          const remainingCooldown = Math.ceil(60 - elapsedSeconds);
          return new Response(
            JSON.stringify({
              error: `Please wait ${remainingCooldown} second${remainingCooldown === 1 ? "" : "s"} before requesting another OTP.`,
              retry_after_seconds: remainingCooldown,
            }),
            { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
          );
        }
      }

      const now = new Date();

      // Invalidate any previous active reset challenges for this user
      await db
        .from("password_reset_challenges")
        .update({ invalidated_at: now.toISOString() })
        .eq("user_id", user.id)
        .is("consumed_at", null)
        .is("invalidated_at", null);

      // Generate 6-digit OTP and store HMAC digest
      const otpCode = generateSixDigitOtp();
      const challengeId = crypto.randomUUID();
      const purpose = "password_reset_otp";
      const hmacSecret = getHmacSecret();
      const otpDigest = await computeOtpDigest(challengeId, purpose, otpCode, hmacSecret);
      const expiresAt = new Date(now.getTime() + 10 * 60 * 1000).toISOString(); // 10 minutes

      const { error: insertError } = await db
        .from("password_reset_challenges")
        .insert({
          id: challengeId,
          user_id: user.id,
          otp_digest: otpDigest,
          failed_attempts: 0,
          expires_at: expiresAt,
          created_at: now.toISOString(),
        });

      if (insertError) {
        console.error("Failed to insert password reset challenge:", insertError);
        return new Response(
          JSON.stringify({ error: "Failed to initiate password recovery. Please try again." }),
          { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const mailResult = await sendPasswordResetEmail(user.email, otpCode);

      await logAuditEvent(req, "password_reset_otp_sent", {
        userId: user.id,
        metadata: { email_sent: mailResult.success, mail_error: mailResult.error },
      });

      if (!mailResult.success) {
        return new Response(
          JSON.stringify({
            error: "Failed to deliver recovery email. Please try again shortly.",
            smtp_error: mailResult.error,
          }),
          { status: 502, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      return new Response(
        JSON.stringify({
          success: true,
          message: "A 6-digit recovery OTP has been sent to your email.",
          email_masked: maskEmail(user.email),
          resend_cooldown_seconds: 60,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // =========================================================================
    // STEP 2: VERIFY 6-DIGIT RECOVERY OTP
    // =========================================================================
    if (action === "verify_otp") {
      const otpCode = typeof body.otp_code === "string" ? body.otp_code.trim() : "";

      if (!/^\d{6}$/.test(otpCode)) {
        return new Response(
          JSON.stringify({ error: "Recovery OTP must be exactly 6 digits." }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const ipLimit = await checkRateLimit(`ip:${clientIp}:verify_reset_otp`, 20, 900);
      if (!ipLimit.allowed) {
        return new Response(
          JSON.stringify({
            error: "Too many OTP verification attempts. Please try again later.",
            retry_after_seconds: ipLimit.retryAfterSeconds,
          }),
          { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const { data: user } = await db
        .from("app_users")
        .select("id, email, account_status")
        .eq("email", email)
        .maybeSingle();

      if (!user) {
        return new Response(
          JSON.stringify({ error: "Invalid or expired recovery OTP." }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const now = new Date();

      const { data: challenge } = await db
        .from("password_reset_challenges")
        .select("*")
        .eq("user_id", user.id)
        .is("verified_at", null)
        .is("consumed_at", null)
        .is("invalidated_at", null)
        .gt("expires_at", now.toISOString())
        .order("created_at", { ascending: false })
        .limit(1)
        .maybeSingle();

      if (!challenge) {
        return new Response(
          JSON.stringify({
            error: "Recovery OTP has expired or is invalid. Please request a new OTP.",
          }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      if (challenge.failed_attempts >= 5) {
        await db
          .from("password_reset_challenges")
          .update({ invalidated_at: now.toISOString() })
          .eq("id", challenge.id);

        return new Response(
          JSON.stringify({
            error: "Maximum OTP attempts exceeded. Please request a new recovery OTP.",
          }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const hmacSecret = getHmacSecret();
      const isValid = await verifyOtpDigest(
        challenge.id,
        "password_reset_otp",
        otpCode,
        challenge.otp_digest,
        hmacSecret,
      );

      if (!isValid) {
        const newFailedAttempts = challenge.failed_attempts + 1;
        const willInvalidate = newFailedAttempts >= 5;

        await db
          .from("password_reset_challenges")
          .update({
            failed_attempts: newFailedAttempts,
            ...(willInvalidate ? { invalidated_at: now.toISOString() } : {}),
          })
          .eq("id", challenge.id);

        await logAuditEvent(req, "password_reset_otp_failed", {
          userId: user.id,
          metadata: { failed_attempts: newFailedAttempts, exhausted: willInvalidate },
        });

        const remaining = Math.max(0, 5 - newFailedAttempts);
        return new Response(
          JSON.stringify({
            error: willInvalidate
              ? "Maximum attempts exceeded. Please request a new recovery OTP."
              : `Invalid recovery OTP. ${remaining} attempt${remaining === 1 ? "" : "s"} remaining.`,
            remaining_attempts: remaining,
          }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // OTP is valid -> Issue short-lived reset_token for step 3
      const resetToken = generateOpaqueToken();
      const resetTokenHash = await hashToken(resetToken);
      const resetExpiresAt = new Date(now.getTime() + 10 * 60 * 1000).toISOString();

      await db
        .from("password_reset_challenges")
        .update({
          verified_at: now.toISOString(),
          reset_token_hash: resetTokenHash,
          expires_at: resetExpiresAt,
        })
        .eq("id", challenge.id);

      await logAuditEvent(req, "password_reset_otp_verified", {
        userId: user.id,
      });

      return new Response(
        JSON.stringify({
          success: true,
          message: "OTP verified! Please enter your new password.",
          reset_token: resetToken,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // =========================================================================
    // STEP 3: RESET PASSWORD IN DATABASE
    // =========================================================================
    if (action === "reset_password") {
      const resetToken = typeof body.reset_token === "string" ? body.reset_token.trim() : "";
      const newPassword = typeof body.new_password === "string" ? body.new_password : "";

      if (!resetToken) {
        return new Response(
          JSON.stringify({ error: "Missing reset authorization token. Please verify OTP again." }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const passwordValidation = validatePasswordPolicy(newPassword);
      if (!passwordValidation.valid) {
        return new Response(
          JSON.stringify({ error: passwordValidation.message }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const { data: user } = await db
        .from("app_users")
        .select("id, email, account_status, email_verified_at")
        .eq("email", email)
        .maybeSingle();

      if (!user) {
        return new Response(
          JSON.stringify({ error: "Account not found." }),
          { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      const now = new Date();
      const resetTokenHash = await hashToken(resetToken);

      const { data: challenge } = await db
        .from("password_reset_challenges")
        .select("*")
        .eq("user_id", user.id)
        .eq("reset_token_hash", resetTokenHash)
        .not("verified_at", "is", null)
        .is("consumed_at", null)
        .is("invalidated_at", null)
        .gt("expires_at", now.toISOString())
        .maybeSingle();

      if (!challenge) {
        return new Response(
          JSON.stringify({
            error: "Password reset session has expired or is invalid. Please request a new OTP.",
          }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // Consume challenge
      await db
        .from("password_reset_challenges")
        .update({ consumed_at: now.toISOString() })
        .eq("id", challenge.id);

      // Hash new password and update custom_auth.app_users
      const newPasswordHash = await hashPassword(newPassword);

      const updatePayload: Record<string, unknown> = {
        password_hash: newPasswordHash,
        password_changed_at: now.toISOString(),
        updated_at: now.toISOString(),
      };

      // If account was still pending email verification, proving email ownership via OTP activates it
      if (user.account_status === "pending") {
        updatePayload.account_status = "active";
        updatePayload.email_verified_at = user.email_verified_at || now.toISOString();
      }

      const { error: updateError } = await db
        .from("app_users")
        .update(updatePayload)
        .eq("id", user.id);

      if (updateError) {
        console.error("Failed to update user password:", updateError);
        return new Response(
          JSON.stringify({ error: "Failed to update password. Please try again." }),
          { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }

      // Revoke all active sessions for security after password reset
      await db
        .from("auth_sessions")
        .update({
          revoked_at: now.toISOString(),
          revocation_reason: "password_reset",
        })
        .eq("user_id", user.id)
        .is("revoked_at", null);

      await logAuditEvent(req, "password_reset_completed", {
        userId: user.id,
      });

      return new Response(
        JSON.stringify({
          success: true,
          message: "Your password has been updated successfully. You can now sign in.",
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({ error: "Unsupported action." }),
      { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Password reset handler error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred during password recovery." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});

