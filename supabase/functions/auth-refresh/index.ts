import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import {
  generateOpaqueToken,
  hashToken,
} from "./_shared/crypto.ts";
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
    const refreshToken = typeof body.refresh_token === "string" ? body.refresh_token.trim() : "";

    if (!refreshToken) {
      return new Response(
        JSON.stringify({ error: "Refresh token is required." }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const ipLimit = await checkRateLimit(`ip:${clientIp}:refresh`, 30, 900);
    if (!ipLimit.allowed) {
      return new Response(
        JSON.stringify({
          error: "Too many token refresh requests. Please wait before retrying.",
          retry_after_seconds: ipLimit.retryAfterSeconds,
        }),
        { status: 429, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const db = getServiceClient();
    const tokenHash = await hashToken(refreshToken);
    const now = new Date();

    // Look up session by refresh token hash
    const { data: session } = await db
      .from("auth_sessions")
      .select("*")
      .eq("refresh_token_hash", tokenHash)
      .maybeSingle();

    if (!session) {
      await logAuditEvent(req, "token_refresh_failed_not_found");
      return new Response(
        JSON.stringify({ error: "Invalid refresh token." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 1. REUSE DETECTION: If token was already revoked, terminate the entire session family!
    if (session.revoked_at !== null) {
      console.warn(`Token reuse detected for session family ${session.session_family_id}!`);
      await db
        .from("auth_sessions")
        .update({
          revoked_at: now.toISOString(),
          revocation_reason: "family_revocation_reuse_detected",
        })
        .eq("session_family_id", session.session_family_id)
        .is("revoked_at", null);

      await logAuditEvent(req, "token_reuse_detected", {
        userId: session.user_id,
        metadata: {
          session_family_id: session.session_family_id,
          original_revocation_reason: session.revocation_reason,
        },
      });

      return new Response(
        JSON.stringify({
          error: "Session terminated due to security revocation. Please log in again.",
        }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 2. Check Expiry
    if (
      new Date(session.refresh_expires_at) < now ||
      new Date(session.absolute_expires_at) < now
    ) {
      await db
        .from("auth_sessions")
        .update({
          revoked_at: now.toISOString(),
          revocation_reason: "expired",
        })
        .eq("id", session.id);

      return new Response(
        JSON.stringify({ error: "Session has expired. Please log in again." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 3. Verify user active status
    const { data: user } = await db
      .from("app_users")
      .select("id, account_status")
      .eq("id", session.user_id)
      .single();

    if (!user || user.account_status !== "active") {
      return new Response(
        JSON.stringify({ error: "Account is no longer active." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 4. Rotate tokens: revoke current session as rotated
    await db
      .from("auth_sessions")
      .update({
        revoked_at: now.toISOString(),
        revocation_reason: "rotated",
      })
      .eq("id", session.id);

    // Issue new pair
    const newAccessToken = generateOpaqueToken();
    const newRefreshToken = generateOpaqueToken();

    const newAccessTokenHash = await hashToken(newAccessToken);
    const newRefreshTokenHash = await hashToken(newRefreshToken);

    const newAccessExpiresAt = new Date(now.getTime() + 15 * 60 * 1000).toISOString();
    // Maintain rolling 30-day refresh, bounded by original absolute_expires_at
    const rollingRefresh = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);
    const absExp = new Date(session.absolute_expires_at);
    const newRefreshExpiresAt = (rollingRefresh < absExp ? rollingRefresh : absExp).toISOString();

    await db.from("auth_sessions").insert({
      user_id: session.user_id,
      session_family_id: session.session_family_id,
      access_token_hash: newAccessTokenHash,
      access_expires_at: newAccessExpiresAt,
      refresh_token_hash: newRefreshTokenHash,
      refresh_expires_at: newRefreshExpiresAt,
      absolute_expires_at: session.absolute_expires_at,
      created_at: now.toISOString(),
      last_used_at: now.toISOString(),
    });

    await logAuditEvent(req, "token_rotated", {
      userId: session.user_id,
      metadata: { session_family_id: session.session_family_id },
    });

    return new Response(
      JSON.stringify({
        success: true,
        access_token: newAccessToken,
        refresh_token: newRefreshToken,
        access_expires_at: newAccessExpiresAt,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Token refresh error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred during token refresh." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
