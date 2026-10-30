import { getServiceClient } from "./db.ts";
import { extractClientIp } from "./ratelimit.ts";

export async function logAuditEvent(
  req: Request,
  eventType: string,
  options: {
    userId?: string | null;
    metadata?: Record<string, unknown>;
  } = {},
): Promise<void> {
  try {
    const db = getServiceClient();
    const ipAddress = extractClientIp(req);
    const userAgent = req.headers.get("user-agent") || "unknown";

    await db.from("auth_audit_events").insert({
      event_type: eventType,
      user_id: options.userId || null,
      ip_address: ipAddress,
      user_agent: userAgent,
      metadata: options.metadata || {},
      created_at: new Date().toISOString(),
    });
  } catch (err) {
    // Audit logging should not crash the primary flow, but record to console
    console.error("Failed to write audit event:", eventType, err);
  }
}
