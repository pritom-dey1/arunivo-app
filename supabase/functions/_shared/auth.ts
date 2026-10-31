import { getServiceClient } from "./db.ts";
import { hashToken } from "./crypto.ts";

export interface UserRecord {
  id: string;
  full_name: string;
  email: string;
  phone: string;
  role: "patient" | "doctor";
  account_status: "pending" | "active" | "suspended";
  email_verified_at: string | null;
  doctor_approval_status: "pending" | "approved" | "rejected" | null;
  terms_version: string;
  privacy_policy_version: string;
  created_at: string;
  updated_at: string;
}

export interface SessionRecord {
  id: string;
  user_id: string;
  session_family_id: string;
  access_token_hash: string;
  access_expires_at: string;
  refresh_token_hash: string;
  refresh_expires_at: string;
  absolute_expires_at: string;
  revoked_at: string | null;
  revocation_reason: string | null;
  created_at: string;
  last_used_at: string;
}

export function normalizeEmail(email: string): string {
  return email.toLowerCase().trim();
}

export function normalizeBangladeshPhone(phone: string): string {
  let cleaned = phone.replace(/[\s\-()]/g, "");
  if (cleaned.startsWith("+880")) {
    cleaned = cleaned.substring(4);
  } else if (cleaned.startsWith("880")) {
    cleaned = cleaned.substring(3);
  }
  if (!cleaned.startsWith("0") && cleaned.startsWith("1")) {
    cleaned = "0" + cleaned;
  }
  if (cleaned.startsWith("01")) {
    return "+88" + cleaned;
  }
  return cleaned;
}

export function isValidBangladeshPhone(phone: string): boolean {
  return /^\+8801[3-9][0-9]{8}$/.test(phone);
}

export function isValidEmail(email: string): boolean {
  return /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/.test(email);
}

export function validatePasswordPolicy(password: string): { valid: boolean; message?: string } {
  if (password.length < 8) {
    return { valid: false, message: "Password must be at least 8 characters long." };
  }
  if (!/[A-Z]/.test(password)) {
    return { valid: false, message: "Password must contain at least one uppercase letter." };
  }
  if (!/[a-z]/.test(password)) {
    return { valid: false, message: "Password must contain at least one lowercase letter." };
  }
  if (!/[0-9]/.test(password)) {
    return { valid: false, message: "Password must contain at least one number." };
  }
  if (!/[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`';]/.test(password)) {
    return { valid: false, message: "Password must contain at least one special character." };
  }
  return { valid: true };
}

export function maskEmail(email: string): string {
  const parts = email.split("@");
  if (parts.length !== 2) return email;
  const name = parts[0];
  const domain = parts[1];
  if (name.length <= 2) {
    return `${name[0]}*@${domain}`;
  }
  return `${name[0]}${"*".repeat(Math.max(3, name.length - 2))}${name[name.length - 1]}@${domain}`;
}

export function getHmacSecret(): string {
  const secret = Deno.env.get("OTP_HMAC_SECRET");
  if (secret && secret.trim().length > 0) {
    return secret;
  }
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (serviceKey && serviceKey.trim().length > 0) {
    return `arunivo_otp_hmac:${serviceKey}`;
  }
  return "arunivo_internal_default_hmac_secret_2026_change_in_production";
}

export async function authenticateSession(req: Request): Promise<{
  user: UserRecord;
  session: SessionRecord;
} | null> {
  const authHeader = req.headers.get("authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return null;
  }

  const token = authHeader.substring(7).trim();
  if (!token) return null;

  const tokenHash = await hashToken(token);
  const db = getServiceClient();
  const now = new Date().toISOString();

  // Look up session
  const { data: session } = await db
    .from("auth_sessions")
    .select("*")
    .eq("access_token_hash", tokenHash)
    .is("revoked_at", null)
    .gt("access_expires_at", now)
    .gt("absolute_expires_at", now)
    .maybeSingle();

  if (!session) {
    return null;
  }

  // Look up user
  const { data: user } = await db
    .from("app_users")
    .select("*")
    .eq("id", session.user_id)
    .maybeSingle();

  if (!user || user.account_status !== "active") {
    return null;
  }

  // Update last_used_at on session
  await db
    .from("auth_sessions")
    .update({ last_used_at: now })
    .eq("id", session.id);

  return { user: user as UserRecord, session: session as SessionRecord };
}
