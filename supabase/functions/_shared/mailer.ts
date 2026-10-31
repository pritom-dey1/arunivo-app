// SMTP delivery module for Gmail using native Deno.connectTls on Port 465 (Implicit TLS)
// Supports multi-part MIME (Plain Text + Premium Responsive HTML)

export interface SendMailOptions {
  to: string;
  subject: string;
  text: string;
  html?: string;
}

export interface MailDeliveryResult {
  success: boolean;
  error?: string;
}

/**
 * Builds a clean, responsive, high-end HTML email template for Arunivo
 */
function renderArunivoEmailHtml({
  badgeText,
  title,
  subtext,
  otpCode,
  noteText,
}: {
  badgeText: string;
  title: string;
  subtext: string;
  otpCode: string;
  noteText: string;
}): string {
  // Format OTP with subtle letter-spacing for visual appeal
  const formattedOtp = otpCode.split("").join("&nbsp;&nbsp;");

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title}</title>
</head>
<body style="margin: 0; padding: 0; background-color: #030a1a; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; -webkit-font-smoothing: antialiased;">
  <table role="presentation" width="100%" border="0" cellspacing="0" cellpadding="0" style="background-color: #030a1a; min-height: 100vh; padding: 40px 16px;">
    <tr>
      <td align="center" valign="top">
        <!-- Main Card Container -->
        <table role="presentation" width="100%" border="0" cellspacing="0" cellpadding="0" style="max-width: 520px; background: #0c162d; border-radius: 24px; border: 1px solid #1e2c4f; box-shadow: 0 20px 45px rgba(0, 0, 0, 0.45); overflow: hidden;">
          
          <!-- Top Accent Banner -->
          <tr>
            <td style="background: linear-gradient(90deg, #2563eb 0%, #0d9488 100%); height: 5px; line-height: 5px; font-size: 5px;">&nbsp;</td>
          </tr>

          <!-- Header with Logo -->
          <tr>
            <td align="center" style="padding: 40px 32px 24px 32px;">
              <table role="presentation" border="0" cellspacing="0" cellpadding="0">
                <tr>
                  <td align="center" style="background: linear-gradient(135deg, #1d4ed8 0%, #0f766e 100%); width: 52px; height: 52px; border-radius: 16px; border: 1px solid rgba(255, 255, 255, 0.15);">
                    <span style="font-size: 26px; line-height: 52px; color: #ffffff; display: block;">✚</span>
                  </td>
                </tr>
              </table>
              <h1 style="margin: 16px 0 0 0; color: #ffffff; font-size: 24px; font-weight: 800; letter-spacing: 0.5px;">ARUNIVO</h1>
              <p style="margin: 4px 0 0 0; color: #64748b; font-size: 13px; font-weight: 500; text-transform: uppercase; letter-spacing: 1.5px;">Healthcare Platform • Bangladesh</p>
            </td>
          </tr>

          <!-- Badge & Content -->
          <tr>
            <td align="center" style="padding: 0 36px;">
              <div style="display: inline-block; background-color: rgba(37, 99, 235, 0.15); border: 1px solid rgba(37, 99, 235, 0.35); border-radius: 20px; padding: 6px 16px; margin-bottom: 20px;">
                <span style="color: #60a5fa; font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px;">${badgeText}</span>
              </div>
              <h2 style="margin: 0 0 12px 0; color: #f8fafc; font-size: 20px; font-weight: 700; line-height: 1.3;">${title}</h2>
              <p style="margin: 0 0 28px 0; color: #94a3b8; font-size: 14.5px; line-height: 1.6;">${subtext}</p>
            </td>
          </tr>

          <!-- Verification OTP Box -->
          <tr>
            <td align="center" style="padding: 0 36px;">
              <table role="presentation" width="100%" border="0" cellspacing="0" cellpadding="0" style="background: #060e22; border-radius: 18px; border: 1px dashed #2a3c6b; padding: 24px 16px;">
                <tr>
                  <td align="center">
                    <p style="margin: 0 0 8px 0; color: #64748b; font-size: 11.5px; font-weight: 600; text-transform: uppercase; letter-spacing: 1.5px;">Your One-Time Code</p>
                    <div style="font-family: 'Courier New', Courier, monospace; font-size: 34px; font-weight: 800; color: #38bdf8; letter-spacing: 6px; text-shadow: 0 0 20px rgba(56, 189, 248, 0.35); padding: 8px 0;">
                      ${formattedOtp}
                    </div>
                    <p style="margin: 8px 0 0 0; color: #94a3b8; font-size: 12.5px;">
                      ⏱ Expires in <strong style="color: #f1f5f9;">10 minutes</strong>
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Security Note / Disclaimer -->
          <tr>
            <td style="padding: 28px 36px 36px 36px;">
              <table role="presentation" width="100%" border="0" cellspacing="0" cellpadding="0" style="background-color: rgba(15, 23, 42, 0.6); border-radius: 12px; border-left: 3px solid #f59e0b; padding: 14px 16px;">
                <tr>
                  <td>
                    <p style="margin: 0; color: #cbd5e1; font-size: 12.5px; line-height: 1.5;">
                      🔒 <strong style="color: #fbbf24;">Security Notice:</strong> ${noteText}
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td align="center" style="background-color: #080f20; border-top: 1px solid #16223d; padding: 24px 32px;">
              <p style="margin: 0 0 8px 0; color: #64748b; font-size: 12px; line-height: 1.5;">
                This automated email was sent securely by <strong>Arunivo</strong>.<br>
                Connecting Patients, Doctors & Blood Donors across Bangladesh.
              </p>
              <p style="margin: 0; color: #475569; font-size: 11px;">
                © ${new Date().getFullYear()} Arunivo Healthcare. All rights reserved.
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
</body>
</html>`;
}

/**
 * Sends a premium branded verification email for account signup.
 */
export async function sendVerificationEmail(toEmail: string, otpCode: string): Promise<MailDeliveryResult> {
  const user = Deno.env.get("GMAIL_SMTP_USER");
  const password = Deno.env.get("GMAIL_SMTP_APP_PASSWORD");
  const from = Deno.env.get("MAIL_FROM") || user || "no-reply@arunivo.com";

  if (!user || !password) {
    const msg = "GMAIL_SMTP_USER or GMAIL_SMTP_APP_PASSWORD secret is not configured in Supabase.";
    console.error(msg);
    return { success: false, error: msg };
  }

  const subject = "Verify your Arunivo account";
  const text =
    `Your Arunivo verification code is: ${otpCode}\n\n` +
    `This code expires in 10 minutes.\n` +
    `Do not share this code with anyone.\n` +
    `If you did not request this, please ignore this email.`;

  const html = renderArunivoEmailHtml({
    badgeText: "Account Verification",
    title: "Welcome to Arunivo",
    subtext: "Thank you for joining Arunivo. Please use the verification code below to confirm your email and complete registration.",
    otpCode,
    noteText: "Never share this code with anyone. Arunivo support will never ask for your verification code.",
  });

  return await sendSmtpOverTls({
    to: toEmail,
    subject,
    text,
    html,
    from,
    user,
    password,
  });
}

/**
 * Sends a premium branded password reset recovery email.
 */
export async function sendPasswordResetEmail(toEmail: string, otpCode: string): Promise<MailDeliveryResult> {
  const user = Deno.env.get("GMAIL_SMTP_USER");
  const password = Deno.env.get("GMAIL_SMTP_APP_PASSWORD");
  const from = Deno.env.get("MAIL_FROM") || user || "no-reply@arunivo.com";

  if (!user || !password) {
    const msg = "GMAIL_SMTP_USER or GMAIL_SMTP_APP_PASSWORD secret is not configured in Supabase.";
    console.error(msg);
    return { success: false, error: msg };
  }

  const subject = "Reset your Arunivo password";
  const text =
    `Your Arunivo password recovery code is: ${otpCode}\n\n` +
    `This 6-digit code expires in 10 minutes.\n` +
    `Do not share this code with anyone.\n` +
    `If you did not request a password reset, you can safely ignore this email.`;

  const html = renderArunivoEmailHtml({
    badgeText: "Password Recovery",
    title: "Reset Your Password",
    subtext: "We received a request to reset your Arunivo account password. Use the 6-digit OTP code below to proceed.",
    otpCode,
    noteText: "If you did not request a password reset, your account is safe and you can safely disregard this message.",
  });

  return await sendSmtpOverTls({
    to: toEmail,
    subject,
    text,
    html,
    from,
    user,
    password,
  });
}

interface SmtpSessionOptions {
  to: string;
  subject: string;
  text: string;
  html?: string;
  from: string;
  user: string;
  password: string;
}

async function sendSmtpOverTls(opts: SmtpSessionOptions): Promise<MailDeliveryResult> {
  let conn: Deno.TlsConn | null = null;
  try {
    conn = await Deno.connectTls({
      hostname: "smtp.gmail.com",
      port: 465,
    });

    const reader = conn.readable.getReader();
    const writer = conn.writable.getWriter();
    const decoder = new TextDecoder();
    const encoder = new TextEncoder();

    async function readResponse(): Promise<string> {
      let accumulated = "";
      while (true) {
        const { value, done } = await reader.read();
        if (done) break;
        accumulated += decoder.decode(value);
        const lines = accumulated.trim().split("\r\n");
        const lastLine = lines[lines.length - 1];
        if (lastLine && /^\d{3}\s/.test(lastLine)) {
          break;
        }
      }
      return accumulated;
    }

    async function sendCommand(cmd: string): Promise<string> {
      await writer.write(encoder.encode(cmd + "\r\n"));
      return await readResponse();
    }

    // 1. Initial greeting
    const greeting = await readResponse();
    if (!greeting.startsWith("220")) {
      throw new Error(`Unexpected SMTP greeting: ${greeting}`);
    }

    // 2. EHLO
    const ehloResp = await sendCommand("EHLO localhost");
    if (!ehloResp.startsWith("250")) {
      throw new Error(`EHLO rejected: ${ehloResp}`);
    }

    // 3. AUTH LOGIN
    const authResp = await sendCommand("AUTH LOGIN");
    if (!authResp.startsWith("334")) {
      throw new Error(`AUTH LOGIN refused: ${authResp}`);
    }

    // 4. Send Base64 Username
    const userB64 = btoa(opts.user);
    const userResp = await sendCommand(userB64);
    if (!userResp.startsWith("334")) {
      throw new Error(`Username prompt failed: ${userResp}`);
    }

    // 5. Send Base64 Password
    const passB64 = btoa(opts.password.replace(/\s+/g, ""));
    const passResp = await sendCommand(passB64);
    if (!passResp.startsWith("235")) {
      throw new Error(`SMTP authentication failed: ${passResp}`);
    }

    // 6. MAIL FROM
    const mailFromResp = await sendCommand(`MAIL FROM:<${opts.from}>`);
    if (!mailFromResp.startsWith("250")) {
      throw new Error(`MAIL FROM failed: ${mailFromResp}`);
    }

    // 7. RCPT TO
    const rcptResp = await sendCommand(`RCPT TO:<${opts.to}>`);
    if (!rcptResp.startsWith("250")) {
      throw new Error(`RCPT TO failed: ${rcptResp}`);
    }

    // 8. DATA
    const dataResp = await sendCommand("DATA");
    if (!dataResp.startsWith("354")) {
      throw new Error(`DATA command rejected: ${dataResp}`);
    }

    // 9. Build MIME message (supports Multipart Alternative with Plain Text + HTML)
    let rawMessage: string;

    if (opts.html) {
      const boundary = `----=_Part_${crypto.randomUUID().replace(/-/g, "")}`;
      rawMessage = [
        `From: Arunivo <${opts.from}>`,
        `To: <${opts.to}>`,
        `Subject: ${opts.subject}`,
        `Date: ${new Date().toUTCString()}`,
        `MIME-Version: 1.0`,
        `Content-Type: multipart/alternative; boundary="${boundary}"`,
        "",
        `--${boundary}`,
        `Content-Type: text/plain; charset=UTF-8`,
        `Content-Transfer-Encoding: 8bit`,
        "",
        opts.text,
        "",
        `--${boundary}`,
        `Content-Type: text/html; charset=UTF-8`,
        `Content-Transfer-Encoding: 8bit`,
        "",
        opts.html,
        "",
        `--${boundary}--`,
        ".",
      ].join("\r\n");
    } else {
      rawMessage = [
        `From: Arunivo <${opts.from}>`,
        `To: <${opts.to}>`,
        `Subject: ${opts.subject}`,
        `Date: ${new Date().toUTCString()}`,
        `MIME-Version: 1.0`,
        `Content-Type: text/plain; charset=UTF-8`,
        `Content-Transfer-Encoding: 8bit`,
        "",
        opts.text,
        ".",
      ].join("\r\n");
    }

    const sendResp = await sendCommand(rawMessage);
    if (!sendResp.startsWith("250")) {
      throw new Error(`Message delivery rejected: ${sendResp}`);
    }

    // 10. QUIT
    await sendCommand("QUIT");

    reader.releaseLock();
    writer.releaseLock();
    conn.close();

    return { success: true };
  } catch (err: unknown) {
    const errorMsg = err instanceof Error ? err.message : String(err);
    console.error("SMTP delivery failure:", errorMsg);
    if (conn) {
      try {
        conn.close();
      } catch (_) {
        // ignore
      }
    }
    return { success: false, error: errorMsg };
  }
}
