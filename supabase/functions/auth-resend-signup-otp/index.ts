import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import { generateSixDigitOtp, computeOtpDigest } from "./_shared/crypto.ts";
import { getHmacSecret, maskEmail } from "./_shared/auth.ts";
import { checkRateLimit, extractClientIp } from "./_shared/ratelimit.ts";
import { logAuditEvent } from "./_shared/audit.ts";
import { sendVerificationEmail } from "./_shared/mailer.ts";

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
    const userId = typeof body.user_id === "string" ? body.user_id.trim() : "";

    if (!userId) {
      return new Response(
        JSON.stringify({ error: "User ID is required to resend verification code." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Rate limit per IP
    const ipLimit = await checkRateLimit(`ip:${clientIp}:resend_otp`, 10, 3600);
    if (!ipLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many resend requests from this connection. Please try again later.",
          retry_after_seconds: ipLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Rate limit per user (max 5 per hour)
    const userLimit = await checkRateLimit(`user:${userId}:resend_otp`, 5, 3600);
    if (!userLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many OTP requests for this account. Please wait before requesting another.",
          retry_after_seconds: userLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const db = getServiceClient();

    // Check user exists and is pending
    const { data: user } = await db
      .from("app_users")
      .select("id, email, account_status")
      .eq("id", userId)
      .maybeSingle();

    if (!user || user.account_status !== "pending") {
      return new Response(
        JSON.stringify({ error: "No pending account found awaiting verification." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Check 60-second cooldown from most recent challenge
    const { data: latestChallenge } = await db
      .from("signup_verification_challenges")
      .select("created_at")
      .eq("user_id", userId)
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();

    if (latestChallenge) {
      const elapsedSeconds = (Date.now() - new Date(latestChallenge.created_at).getTime()) / 1000;
      if (elapsedSeconds < 60) {
        const remainingCooldown = Math.ceil(60 - elapsedSeconds);
        return new Response(
          JSON.stringify({
            error: `Please wait ${remainingCooldown} second${remainingCooldown === 1 ? "" : "s"} before requesting a new code.`,
            retry_after_seconds: remainingCooldown,
          }),
          { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
        );
      }
    }

    const now = new Date();

    // Invalidate existing active challenges
    await db
      .from("signup_verification_challenges")
      .update({ invalidated_at: now.toISOString() })
      .eq("user_id", userId)
      .is("consumed_at", null)
      .is("invalidated_at", null);

    // Generate new OTP
    const otpCode = generateSixDigitOtp();
    const challengeId = crypto.randomUUID();
    const purpose = "signup_email_verification";
    const hmacSecret = getHmacSecret();
    const otpDigest = await computeOtpDigest(challengeId, purpose, otpCode, hmacSecret);
    const expiresAt = new Date(now.getTime() + 10 * 60 * 1000).toISOString();

    await db.from("signup_verification_challenges").insert({
      id: challengeId,
      user_id: userId,
      purpose,
      otp_digest: otpDigest,
      failed_attempts: 0,
      expires_at: expiresAt,
      created_at: now.toISOString(),
    });

    const mailResult = await sendVerificationEmail(user.email, otpCode);

    await logAuditEvent(req, "signup_otp_resent", {
      userId,
      metadata: { email_sent: mailResult.success, mail_error: mailResult.error },
    });

    if (!mailResult.success) {
      return new Response(
        JSON.stringify({
          success: true,
          email_delivery_failed: true,
          message: "New code generated, but email delivery encountered an issue.",
          smtp_error: mailResult.error,
          email_masked: maskEmail(user.email),
          resend_cooldown_seconds: 60,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: "A new verification code has been sent to your email.",
        email_masked: maskEmail(user.email),
        resend_cooldown_seconds: 60,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Resend OTP error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred while resending verification code." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
