import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { getServiceClient } from "./_shared/db.ts";
import { hashToken } from "./_shared/crypto.ts";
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

  try {
    const db = getServiceClient();
    const now = new Date().toISOString();
    let tokenFound = false;
    let userId: string | null = null;

    // Check Bearer access token
    const authHeader = req.headers.get("authorization");
    if (authHeader && authHeader.startsWith("Bearer ")) {
      const accessToken = authHeader.substring(7).trim();
      if (accessToken) {
        const accessHash = await hashToken(accessToken);
        const { data: session } = await db
          .from("auth_sessions")
          .update({
            revoked_at: now,
            revocation_reason: "logout",
          })
          .eq("access_token_hash", accessHash)
          .is("revoked_at", null)
          .select("user_id")
          .maybeSingle();

        if (session) {
          tokenFound = true;
          userId = session.user_id;
        }
      }
    }

    // Check optional refresh token body
    try {
      const body = await req.json();
      if (body && typeof body.refresh_token === "string") {
        const refreshHash = await hashToken(body.refresh_token.trim());
        const { data: session } = await db
          .from("auth_sessions")
          .update({
            revoked_at: now,
            revocation_reason: "logout",
          })
          .eq("refresh_token_hash", refreshHash)
          .is("revoked_at", null)
          .select("user_id")
          .maybeSingle();

        if (session) {
          tokenFound = true;
          userId = userId || session.user_id;
        }
      }
    } catch (_) {
      // Body is optional
    }

    await logAuditEvent(req, "logout", { userId });

    return new Response(
      JSON.stringify({ success: true, message: "Logged out successfully." }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Logout error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An error occurred during logout." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
