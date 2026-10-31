// SMTP delivery module for Gmail using native Deno.connectTls on Port 465 (Implicit TLS)

export interface SendMailOptions {
  to: string;
  subject: string;
  text: string;
}

export interface MailDeliveryResult {
  success: boolean;
  error?: string;
}

/**
 * Sends an email using Gmail SMTP via port 465 (Implicit TLS) with certificate validation.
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
  const body =
    `Your Arunivo verification code is: ${otpCode}\n\n` +
    `This code expires in 10 minutes.\n` +
    `Do not share this code.\n` +
    `If you did not request this, ignore this email.`;

  return await sendSmtpOverTls({
    to: toEmail,
    subject,
    text: body,
    from,
    user,
    password,
  });
}

/**
 * Sends a 6-digit password recovery OTP email using Gmail SMTP via port 465 (Implicit TLS).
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
  const body =
    `Your Arunivo password recovery code is: ${otpCode}\n\n` +
    `This 6-digit code expires in 10 minutes.\n` +
    `Do not share this code with anyone.\n` +
    `If you did not request a password reset, you can safely ignore this email.`;

  return await sendSmtpOverTls({
    to: toEmail,
    subject,
    text: body,
    from,
    user,
    password,
  });
}

interface SmtpSessionOptions {
  to: string;
  subject: string;
  text: string;
  from: string;
  user: string;
  password: string;
}

async function sendSmtpOverTls(opts: SmtpSessionOptions): Promise<MailDeliveryResult> {
  let conn: Deno.TlsConn | null = null;
  try {
    // Attempt connection on Port 465 with implicit TLS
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
        // An SMTP reply line is complete if line has code followed by space (e.g. "250 ")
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

    // 9. Send headers and body
    const rawMessage = [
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
