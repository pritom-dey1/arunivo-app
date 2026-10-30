import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import {
  verifyPassword,
  generateOpaqueToken,
  hashToken,
} from "./_shared/crypto.ts";
import { normalizeEmail, maskEmail, isValidEmail } from "./_shared/auth.ts";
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
    const rawEmail = typeof body.email === "string" ? body.email.trim() : "";
    const password = typeof body.password === "string" ? body.password : "";

    if (!rawEmail || !password) {
      return new Response(
        JSON.stringify({ error: "Email and password are required." }),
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

    // Persistent rate limiting
    const ipLimit = await checkRateLimit(`ip:${clientIp}:login`, 15, 900); // 15 attempts / 15 min
    if (!ipLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many login attempts from this network. Please try again later.",
          retry_after_seconds: ipLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const emailLimit = await checkRateLimit(`email:${email}:login`, 6, 900); // 6 attempts / 15 min
    if (!emailLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many failed login attempts for this account. Please wait 15 minutes.",
          retry_after_seconds: emailLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const db = getServiceClient();

    // Look up user
    const { data: user } = await db
      .from("app_users")
      .select("id, full_name, email, phone, password_hash, role, account_status, doctor_approval_status")
      .eq("email", email)
      .maybeSingle();

    if (!user) {
      // Dummy verification to mitigate timing attacks
      await verifyPassword(
        password,
        "pbkdf2:sha256:210000:0000000000000000000000000000000000000000000000000000000000000000:0000000000000000000000000000000000000000000000000000000000000000",
      );
      await logAuditEvent(req, "login_failed_user_not_found", {
        metadata: { attempted_email: email },
      });
      return new Response(
        JSON.stringify({ error: "Invalid email or password." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const passwordMatches = await verifyPassword(password, user.password_hash);
    if (!passwordMatches) {
      await logAuditEvent(req, "login_failed_bad_password", {
        userId: user.id,
      });
      return new Response(
        JSON.stringify({ error: "Invalid email or password." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    if (user.account_status === "suspended") {
      await logAuditEvent(req, "login_blocked_suspended", { userId: user.id });
      return new Response(
        JSON.stringify({ error: "Your account is suspended. Please contact Arunivo support." }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // If account is pending (unverified), guide to verification without issuing session
    if (user.account_status === "pending") {
      await logAuditEvent(req, "login_unverified_redirect", { userId: user.id });
      return new Response(
        JSON.stringify({
          success: false,
          unverified: true,
          user_id: user.id,
          email_masked: maskEmail(user.email),
          message: "Please verify your email address to complete registration.",
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // Active user: issue high-entropy session
    const now = new Date();
    const sessionFamilyId = crypto.randomUUID();
    const accessToken = generateOpaqueToken();
    const refreshToken = generateOpaqueToken();

    const accessTokenHash = await hashToken(accessToken);
    const refreshTokenHash = await hashToken(refreshToken);

    const accessExpiresAt = new Date(now.getTime() + 15 * 60 * 1000).toISOString();
    const refreshExpiresAt = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000).toISOString();
    const absoluteExpiresAt = refreshExpiresAt;

    await db.from("auth_sessions").insert({
      user_id: user.id,
      session_family_id: sessionFamilyId,
      access_token_hash: accessTokenHash,
      access_expires_at: accessExpiresAt,
      refresh_token_hash: refreshTokenHash,
      refresh_expires_at: refreshExpiresAt,
      absolute_expires_at: absoluteExpiresAt,
      created_at: now.toISOString(),
      last_used_at: now.toISOString(),
    });

    await logAuditEvent(req, "login_success", {
      userId: user.id,
      metadata: { role: user.role },
    });

    return new Response(
      JSON.stringify({
        success: true,
        access_token: accessToken,
        refresh_token: refreshToken,
        access_expires_at: accessExpiresAt,
        user: {
          id: user.id,
          full_name: user.full_name,
          email: user.email,
          phone: user.phone,
          role: user.role,
          account_status: user.account_status,
          doctor_approval_status: user.doctor_approval_status,
        },
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Login error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred during login." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
