import { corsHeaders, handleCors } from "./_shared/cors.ts";
import { authenticateSession } from "./_shared/auth.ts";

Deno.serve(async (req: Request) => {
  const corsResponse = handleCors(req);
  if (corsResponse) return corsResponse;

  if (req.method !== "GET") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const auth = await authenticateSession(req);
    if (!auth) {
      return new Response(
        JSON.stringify({ error: "Unauthorized: Invalid, expired, or revoked session." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    const { user } = auth;

    return new Response(
      JSON.stringify({
        success: true,
        user: {
          id: user.id,
          full_name: user.full_name,
          email: user.email,
          phone: user.phone,
          role: user.role,
          account_status: user.account_status,
          doctor_approval_status: user.doctor_approval_status,
          terms_version: user.terms_version,
          privacy_policy_version: user.privacy_policy_version,
          created_at: user.created_at,
          updated_at: user.updated_at,
        },
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("Auth-me error:", errorMsg);
    return new Response(
      JSON.stringify({ error: "An unexpected error occurred." }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
