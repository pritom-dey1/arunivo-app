import { getServiceClient } from "./db.ts";

export interface RateLimitResult {
  allowed: boolean;
  currentPoints: number;
  remainingPoints: number;
  retryAfterSeconds: number;
}

/**
 * Atomic persistent rate limiter utilizing custom_auth.increment_rate_limit RPC.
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

  const { data: rpcRows, error: rpcError } = await db.rpc(
    "increment_rate_limit",
    {
      p_key: key,
      p_window_seconds: windowSeconds,
    },
  );

  if (!rpcError && Array.isArray(rpcRows) && rpcRows.length > 0) {
    const row = rpcRows[0];
    const currentPoints = Number(row.current_points ?? 1);
    const expireAt = new Date(row.expire_at);
    const remainingSeconds = Math.max(
      1,
      Math.ceil((expireAt.getTime() - now.getTime()) / 1000),
    );

    if (currentPoints > maxPoints) {
      return {
        allowed: false,
        currentPoints,
        remainingPoints: 0,
        retryAfterSeconds: remainingSeconds,
      };
    }

    return {
      allowed: true,
      currentPoints,
      remainingPoints: Math.max(0, maxPoints - currentPoints),
      retryAfterSeconds: 0,
    };
  }

  // Fallback if RPC is unavailable
  const expireAt = new Date(now.getTime() + windowSeconds * 1000);
  const { data: existing } = await db
    .from("auth_rate_limits")
    .select("points, expire_at")
    .eq("key", key)
    .maybeSingle();

  if (!existing || new Date(existing.expire_at) < now) {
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
  // Prioritize Cloudflare's verified connecting IP header to prevent X-Forwarded-For spoofing
  const cfConnectingIp = req.headers.get("cf-connecting-ip");
  if (cfConnectingIp && cfConnectingIp.trim().length > 0) {
    return cfConnectingIp.trim();
  }
  const xRealIp = req.headers.get("x-real-ip");
  if (xRealIp && xRealIp.trim().length > 0) {
    return xRealIp.trim();
  }
  const xForwardedFor = req.headers.get("x-forwarded-for");
  if (xForwardedFor) {
    return xForwardedFor.split(",")[0].trim();
  }
  return "unknown-ip";
}
