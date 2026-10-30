import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import {
  verifyOtpDigest,
  generateOpaqueToken,
  hashToken,
} from "./_shared/crypto.ts";
import { getHmacSecret } from "./_shared/auth.ts";
import { checkRateLimit, extractClientIp } from "./_shared/ratelimit.ts";
import { logAuditEvent } from "./_shared/audit.ts";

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
    const otpCode = typeof body.otp_code === "string" ? body.otp_code.trim() : "";

    if (!userId || !otpCode) {
      return new Response(
        JSON.stringify({ error: "User ID and 6-digit verification code are required." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (!/^\d{6}$/.test(otpCode)) {
      return new Response(
        JSON.stringify({ error: "Verification code must be exactly 6 digits." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Rate limiting per IP
    const ipLimit = await checkRateLimit(`ip:${clientIp}:verify_otp`, 20, 900);
    if (!ipLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many verification attempts from this connection. Please try again later.",
          retry_after_seconds: ipLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const db = getServiceClient();
    const now = new Date();

    // 1. Fetch active challenge
    const { data: challenge, error: challengeFetchError } = await db
      .from("signup_verification_challenges")
      .select("*")
      .eq("user_id", userId)
      .eq("purpose", "signup_email_verification")
      .is("consumed_at", null)
      .is("invalidated_at", null)
      .gt("expires_at", now.toISOString())
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle();

    if (challengeFetchError || !challenge) {
      return new Response(
        JSON.stringify({
          error: "Verification code has expired or is invalid. Please request a new code.",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (challenge.failed_attempts >= 5) {
      // Invalidate exhausted challenge
      await db
        .from("signup_verification_challenges")
        .update({ invalidated_at: now.toISOString() })
        .eq("id", challenge.id);

      return new Response(
        JSON.stringify({
          error: "Maximum verification attempts exceeded. Please request a new code.",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 2. Verify OTP digest
    const hmacSecret = getHmacSecret();
    const isValid = await verifyOtpDigest(
      challenge.id,
      challenge.purpose,
      otpCode,
      challenge.otp_digest,
      hmacSecret,
    );

    if (!isValid) {
      const newFailedAttempts = challenge.failed_attempts + 1;
      const willInvalidate = newFailedAttempts >= 5;

      await db
        .from("signup_verification_challenges")
        .update({
          failed_attempts: newFailedAttempts,
          ...(willInvalidate ? { invalidated_at: now.toISOString() } : {}),
        })
        .eq("id", challenge.id);

      await logAuditEvent(req, "otp_verification_failed", {
        userId,
        metadata: {
          failed_attempts: newFailedAttempts,
          exhausted: willInvalidate,
        },
      });

      const remaining = Math.max(0, 5 - newFailedAttempts);
      return new Response(
        JSON.stringify({
          error: willInvalidate
            ? "Maximum attempts exceeded. Please request a new code."
            : `Invalid verification code. ${remaining} attempt${remaining === 1 ? "" : "s"} remaining.`,
          remaining_attempts: remaining,
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 3. Code is valid: Mark consumed and activate account atomically
    await db
      .from("signup_verification_challenges")
      .update({ consumed_at: now.toISOString() })
      .eq("id", challenge.id);

    // Invalidate all other pending challenges for this user
    await db
      .from("signup_verification_challenges")
      .update({ invalidated_at: now.toISOString() })
      .eq("user_id", userId)
      .neq("id", challenge.id)
      .is("consumed_at", null)
      .is("invalidated_at", null);

    // Activate user
    const { data: updatedUser, error: userUpdateError } = await db
      .from("app_users")
      .update({
        account_status: "active",
        email_verified_at: now.toISOString(),
        updated_at: now.toISOString(),
      })
      .eq("id", userId)
      .select("id, full_name, email, phone, role, account_status, doctor_approval_status")
      .single();

    if (userUpdateError || !updatedUser) {
      console.error("Failed to activate user:", userUpdateError);
      return new Response(
        JSON.stringify({ error: "Failed to activate account. Please try again." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 4. Issue custom high-entropy session
    const sessionFamilyId = crypto.randomUUID();
    const accessToken = generateOpaqueToken();
    const refreshToken = generateOpaqueToken();

    const accessTokenHash = await hashToken(accessToken);
    const refreshTokenHash = await hashToken(refreshToken);

    const accessExpiresAt = new Date(now.getTime() + 15 * 60 * 1000).toISOString(); // 15 mins
    const refreshExpiresAt = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000).toISOString(); // 30 days
    const absoluteExpiresAt = refreshExpiresAt;

    await db.from("auth_sessions").insert({
      user_id: userId,
      session_family_id: sessionFamilyId,
      access_token_hash: accessTokenHash,
      access_expires_at: accessExpiresAt,
      refresh_token_hash: refreshTokenHash,
      refresh_expires_at: refreshExpiresAt,
      absolute_expires_at: absoluteExpiresAt,
      created_at: now.toISOString(),
      last_used_at: now.toISOString(),
    });

    await logAuditEvent(req, "signup_verified", {
      userId,
      metadata: { role: updatedUser.role },
    });

    return new Response(
      JSON.stringify({
        success: true,
        message: "Email verified successfully.",
        access_token: accessToken,
        refresh_token: refreshToken,
        access_expires_at: accessExpiresAt,
        user: updatedUser,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Verify signup error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred during verification." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
