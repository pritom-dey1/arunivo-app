// Cryptographic utilities for custom authentication in Supabase Edge Functions (Deno runtime)

/**
 * Derives a PBKDF2-HMAC-SHA256 password hash using Web Crypto API.
 * Uses 210,000 iterations (OWASP recommendation) and a 32-byte cryptographically secure random salt.
 */
export async function hashPassword(password: string): Promise<string> {
  const salt = new Uint8Array(32);
  crypto.getRandomValues(salt);

  const iterations = 210000;
  const encoder = new TextEncoder();
  const passwordKey = await crypto.subtle.importKey(
    "raw",
    encoder.encode(password),
    { name: "PBKDF2" },
    false,
    ["deriveBits"],
  );

  const derivedBits = await crypto.subtle.deriveBits(
    {
      name: "PBKDF2",
      salt,
      iterations,
      hash: "SHA-256",
    },
    passwordKey,
    256,
  );

  const saltHex = bufferToHex(salt);
  const hashHex = bufferToHex(new Uint8Array(derivedBits));

  return `pbkdf2:sha256:${iterations}:${saltHex}:${hashHex}`;
}

/**
 * Verifies a password against a stored PBKDF2 hash using constant-time comparison.
 */
export async function verifyPassword(password: string, storedHash: string): Promise<boolean> {
  const parts = storedHash.split(":");
  if (parts.length !== 5 || parts[0] !== "pbkdf2" || parts[1] !== "sha256") {
    return false;
  }

  const iterations = parseInt(parts[2], 10);
  const salt = hexToBuffer(parts[3]);
  const expectedHash = hexToBuffer(parts[4]);

  const encoder = new TextEncoder();
  const passwordKey = await crypto.subtle.importKey(
    "raw",
    encoder.encode(password),
    { name: "PBKDF2" },
    false,
    ["deriveBits"],
  );

  const derivedBits = await crypto.subtle.deriveBits(
    {
      name: "PBKDF2",
      salt,
      iterations,
      hash: "SHA-256",
    },
    passwordKey,
    256,
  );

  return timingSafeEqual(new Uint8Array(derivedBits), expectedHash);
}

/**
 * Generates a cryptographically secure 6-digit OTP string.
 */
export function generateSixDigitOtp(): string {
  const array = new Uint32Array(1);
  crypto.getRandomValues(array);
  const code = (array[0] % 1000000).toString().padStart(6, "0");
  return code;
}

/**
 * Computes a keyed HMAC-SHA256 digest bound to the challenge ID and purpose.
 */
export async function computeOtpDigest(
  challengeId: string,
  purpose: string,
  otpCode: string,
  secretKey: string,
): Promise<string> {
  const encoder = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(secretKey),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );

  const dataToSign = `${challengeId}:${purpose}:${otpCode.trim()}`;
  const signature = await crypto.subtle.sign("HMAC", key, encoder.encode(dataToSign));
  return bufferToHex(new Uint8Array(signature));
}

/**
 * Verifies an OTP candidate code against the stored digest using constant-time comparison.
 */
export async function verifyOtpDigest(
  challengeId: string,
  purpose: string,
  candidateCode: string,
  storedDigest: string,
  secretKey: string,
): Promise<boolean> {
  const computed = await computeOtpDigest(challengeId, purpose, candidateCode, secretKey);
  const a = hexToBuffer(computed);
  const b = hexToBuffer(storedDigest);
  return timingSafeEqual(a, b);
}

/**
 * Generates a high-entropy opaque random token (32 bytes = 256 bits = 64 hex characters).
 */
export function generateOpaqueToken(): string {
  const bytes = new Uint8Array(32);
  crypto.getRandomValues(bytes);
  return bufferToHex(bytes);
}

/**
 * Computes SHA-256 hex digest of a token for server-side storage.
 */
export async function hashToken(token: string): Promise<string> {
  const encoder = new TextEncoder();
  const digest = await crypto.subtle.digest("SHA-256", encoder.encode(token));
  return bufferToHex(new Uint8Array(digest));
}

/**
 * Constant-time comparison of two Uint8Arrays to prevent timing attacks.
 */
export function timingSafeEqual(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) {
    return false;
  }
  let c = 0;
  for (let i = 0; i < a.length; i++) {
    c |= a[i] ^ b[i];
  }
  return c === 0;
}

export function bufferToHex(buffer: Uint8Array): string {
  return Array.from(buffer)
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

export function hexToBuffer(hex: string): Uint8Array {
  const bytes = new Uint8Array(hex.length / 2);
  for (let i = 0; i < bytes.length; i++) {
    bytes[i] = parseInt(hex.substr(i * 2, 2), 16);
  }
  return bytes;
}
