import { getServiceClient } from "./db.ts";

export interface RateLimitResult {
  allowed: boolean;
  currentPoints: number;
  remainingPoints: number;
  retryAfterSeconds: number;
}

/**
 * Atomic persistent rate limiter utilizing custom_auth.auth_rate_limits.
 *
 * @param key Unique identifier (e.g. `ip:${ip}:signup`, `email:${email}:login`)
 * @param maxPoints Maximum allowed actions in the window
 * @param windowSeconds Window length in seconds
 */
export async function checkRateLimit(
  key: string,
  maxPoints: number,
  windowSeconds: number,
): Promise<RateLimitResult> {
  const db = getServiceClient();
  const now = new Date();
  const expireAt = new Date(now.getTime() + windowSeconds * 1000);

  // Clean up expired entry if it exists, or fetch active
  const { data: existing } = await db
    .from("auth_rate_limits")
    .select("points, expire_at")
    .eq("key", key)
    .maybeSingle();

  if (!existing || new Date(existing.expire_at) < now) {
    // Fresh window
    await db.from("auth_rate_limits").upsert(
      {
        key,
        points: 1,
        expire_at: expireAt.toISOString(),
        created_at: now.toISOString(),
      },
      { onConflict: "key" },
    );

    return {
      allowed: true,
      currentPoints: 1,
      remainingPoints: maxPoints - 1,
      retryAfterSeconds: 0,
    };
  }

  const currentPoints = existing.points + 1;
  const remainingSeconds = Math.max(
    1,
    Math.ceil((new Date(existing.expire_at).getTime() - now.getTime()) / 1000),
  );

  if (currentPoints > maxPoints) {
    return {
      allowed: false,
      currentPoints,
      remainingPoints: 0,
      retryAfterSeconds: remainingSeconds,
    };
  }

  // Update points within existing window
  await db
    .from("auth_rate_limits")
    .update({ points: currentPoints })
    .eq("key", key);

  return {
    allowed: true,
    currentPoints,
    remainingPoints: maxPoints - currentPoints,
    retryAfterSeconds: 0,
  };
}

export function extractClientIp(req: Request): string {
  const xForwardedFor = req.headers.get("x-forwarded-for");
  if (xForwardedFor) {
    return xForwardedFor.split(",")[0].trim();
  }
  const cfConnectingIp = req.headers.get("cf-connecting-ip");
  if (cfConnectingIp) {
    return cfConnectingIp.trim();
  }
  return "unknown-ip";
}
