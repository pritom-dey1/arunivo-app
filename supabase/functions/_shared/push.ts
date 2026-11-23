import { getPublicServiceClient } from "./db.ts";

export type BloodNotificationType =
  | "offer_submitted"
  | "offer_accepted"
  | "offer_progress_updated"
  | "receipt_confirmed"
  | "urgent_request_created"
  | "new_appointment_booking";

export interface BloodPushNotificationOptions {
  userId: string;
  type: BloodNotificationType;
  title: string;
  body: string;
  requestId?: string | null;
  offerId?: string | null;
  notificationId?: string | null;
  soundAndVibration?: boolean;
  androidChannelId?: string;
}

export interface PushDispatchResult {
  notificationId: string;
  realtimePersisted: boolean;
  fcmAttempted: number;
  fcmDelivered: number;
  staleTokensRemoved: number;
}

interface FcmServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

function base64UrlEncode(input: Uint8Array | string): string {
  const bytes =
    typeof input === "string" ? new TextEncoder().encode(input) : input;
  let binary = "";
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function pemToArrayBuffer(pem: string): ArrayBuffer {
  const b64 = pem
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s+/g, "");
  const binary = atob(b64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes.buffer;
}

/**
 * Generates an OAuth2 access token for Firebase Cloud Messaging HTTP v1 API
 * using WebCrypto RSASSA-PKCS1-v1_5 SHA-256 signing.
 */
async function getFcmAccessToken(
  sa: FcmServiceAccount,
): Promise<string | null> {
  try {
    const nowSec = Math.floor(Date.now() / 1000);
    const header = { alg: "RS256", typ: "JWT" };
    const payload = {
      iss: sa.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      iat: nowSec,
      exp: nowSec + 3600,
    };

    const unsignedToken = `${base64UrlEncode(JSON.stringify(header))}.${base64UrlEncode(JSON.stringify(payload))}`;
    const cryptoKey = await crypto.subtle.importKey(
      "pkcs8",
      pemToArrayBuffer(sa.private_key),
      { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
      false,
      ["sign"],
    );

    const signature = await crypto.subtle.sign(
      "RSASSA-PKCS1-v1_5",
      cryptoKey,
      new TextEncoder().encode(unsignedToken),
    );
    const jwt = `${unsignedToken}.${base64UrlEncode(new Uint8Array(signature))}`;

    const resp = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion: jwt,
      }),
    });

    if (!resp.ok) return null;
    const data = await resp.json();
    return typeof data.access_token === "string" ? data.access_token : null;
  } catch (err) {
    console.error("FCM OAuth2 token error:", err);
    return null;
  }
}

/**
 * Persists a real-time notification in `public.user_notifications` (broadcasting
 * immediately over Supabase Realtime WebSockets) and dispatches native FCM HTTP v1
 * push notifications to all registered device tokens in `public.user_push_tokens`.
 */
export async function dispatchBloodPushNotification(
  opts: BloodPushNotificationOptions,
): Promise<PushDispatchResult> {
  const publicDb = getPublicServiceClient();
  const notificationId =
    opts.notificationId && opts.notificationId.trim().length > 0
      ? opts.notificationId.trim()
      : `NOTIF-${Date.now()}-${crypto.randomUUID().slice(0, 8)}`;
  const soundEnabled = opts.soundAndVibration !== false;
  const androidChannelId =
    opts.androidChannelId ??
    (opts.type === "new_appointment_booking"
      ? (soundEnabled
          ? "arunivo_appointment_channel"
          : "arunivo_appointment_silent_channel")
      : "arunivo_blood_channel");

  let realtimePersisted = false;
  let fcmAttempted = 0;
  let fcmDelivered = 0;
  let staleTokensRemoved = 0;

  if (!opts.userId || opts.userId === "default_user") {
    return {
      notificationId,
      realtimePersisted: false,
      fcmAttempted: 0,
      fcmDelivered: 0,
      staleTokensRemoved: 0,
    };
  }

  // 1. Idempotently persist into public.user_notifications (deduplicated with DB trigger)
  const { error: insertErr } = await publicDb
    .from("user_notifications")
    .upsert(
      {
        id: notificationId,
        user_id: opts.userId,
        type: opts.type,
        title: opts.title,
        body: opts.body,
        request_id: opts.requestId ?? null,
        offer_id: opts.offerId ?? null,
        is_read: false,
        created_at: new Date().toISOString(),
      },
      { onConflict: "id", ignoreDuplicates: true },
    );

  if (insertErr) {
    console.error("Failed to insert user_notification:", insertErr.message);
  } else {
    realtimePersisted = true;
  }

  // 2. Query active FCM device tokens for this user
  const { data: tokenRows, error: tokenErr } = await publicDb
    .from("user_push_tokens")
    .select("id, fcm_token, device_platform")
    .eq("user_id", opts.userId);

  if (tokenErr || !tokenRows || tokenRows.length === 0) {
    return {
      notificationId,
      realtimePersisted,
      fcmAttempted: 0,
      fcmDelivered: 0,
      staleTokensRemoved: 0,
    };
  }

  // 3. Check if FCM_SERVICE_ACCOUNT_JSON is configured for native OS push delivery
  const rawServiceAccount = Deno.env.get("FCM_SERVICE_ACCOUNT_JSON");
  if (!rawServiceAccount) {
    return {
      notificationId,
      realtimePersisted,
      fcmAttempted: 0,
      fcmDelivered: 0,
      staleTokensRemoved: 0,
    };
  }

  let sa: FcmServiceAccount | null = null;
  try {
    sa = JSON.parse(rawServiceAccount) as FcmServiceAccount;
  } catch (_) {
    sa = null;
  }

  if (!sa || !sa.project_id || !sa.client_email || !sa.private_key) {
    return {
      notificationId,
      realtimePersisted,
      fcmAttempted: 0,
      fcmDelivered: 0,
      staleTokensRemoved: 0,
    };
  }

  const accessToken = await getFcmAccessToken(sa);
  if (!accessToken) {
    return {
      notificationId,
      realtimePersisted,
      fcmAttempted: 0,
      fcmDelivered: 0,
      staleTokensRemoved: 0,
    };
  }

  const fcmEndpoint = `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`;

  for (const row of tokenRows) {
    const token = row.fcm_token;
    if (!token || token.startsWith("realtime_")) continue;

    fcmAttempted++;
    try {
      const fcmRes = await fetch(fcmEndpoint, {
        method: "POST",
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          message: {
            token,
            notification: {
              title: opts.title,
              body: opts.body,
            },
            data: {
              notification_id: notificationId,
              type: opts.type,
              request_id: opts.requestId ?? "",
              offer_id: opts.offerId ?? "",
            },
            android: {
              priority: soundEnabled ? "HIGH" : "NORMAL",
              notification: {
                channel_id: androidChannelId,
                ...(soundEnabled ? { sound: "default" } : {}),
              },
            },
            apns: {
              payload: {
                aps: {
                  ...(soundEnabled ? { sound: "default" } : {}),
                },
              },
            },
          },
        }),
      });

      if (fcmRes.ok) {
        fcmDelivered++;
      } else {
        const errText = await fcmRes.text();
        // Auto-remove stale/uninstalled/invalid tokens (UNREGISTERED, 404, or invalid token)
        if (
          fcmRes.status === 404 ||
          errText.includes("UNREGISTERED") ||
          errText.includes("not a valid FCM registration token")
        ) {
          await publicDb
            .from("user_push_tokens")
            .delete()
            .eq("id", row.id);
          staleTokensRemoved++;
        }
      }
    } catch (err) {
      console.error("FCM send error:", err);
    }
  }

  return {
    notificationId,
    realtimePersisted,
    fcmAttempted,
    fcmDelivered,
    staleTokensRemoved,
  };
}

