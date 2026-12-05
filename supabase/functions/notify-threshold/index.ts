// Supabase Edge Function: notify-threshold
//
// Dipanggil aplikasi setelah menyimpan pengeluaran (atau lewat Database Webhook
// pada tabel transactions). Fungsi menghitung total pengeluaran bulan berjalan
// dan bulan sebelumnya untuk satu pengguna, lalu mengirim FCM kalau total bulan
// ini sudah melewati total bulan lalu.
//
// Environment yang dibutuhkan (otomatis tersedia di Supabase):
//   SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, SUPABASE_ANON_KEY
// Tambahan:
//   FCM_SERVICE_ACCOUNT  = isi file service account Firebase (JSON satu baris)
//   WEBHOOK_SECRET       = opsional, untuk menerima payload Database Webhook
//
// Deploy: supabase functions deploy notify-threshold

import { createClient } from "npm:@supabase/supabase-js@2";
import { SignJWT, importPKCS8 } from "npm:jose@5";

const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-webhook-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const MONTH_NAMES = [
  "Januari",
  "Februari",
  "Maret",
  "April",
  "Mei",
  "Juni",
  "Juli",
  "Agustus",
  "September",
  "Oktober",
  "November",
  "Desember",
];

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

/** Menerima `2026-12`, `2026-12-05`, atau ISO timestamp → `2026-12-01`. */
function normalizeMonth(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const match = /^(\d{4})-(\d{2})/.exec(value.trim());
  if (!match) return null;
  const month = Number(match[2]);
  if (month < 1 || month > 12) return null;
  return `${match[1]}-${match[2]}-01`;
}

function addMonth(month: string, delta: number): string {
  const [year, monthNumber] = month.split("-").map(Number);
  return new Date(Date.UTC(year, monthNumber - 1 + delta, 1))
    .toISOString()
    .slice(0, 10);
}

function formatMonth(month: string): string {
  const [year, monthNumber] = month.split("-").map(Number);
  return `${MONTH_NAMES[monthNumber - 1]} ${year}`;
}

function rupiah(value: number): string {
  return `Rp ${Math.round(value).toLocaleString("id-ID")}`;
}

async function getAccessToken(serviceAccount: ServiceAccount): Promise<string> {
  const privateKey = await importPKCS8(serviceAccount.private_key, "RS256");
  const assertion = await new SignJWT({
    scope: "https://www.googleapis.com/auth/firebase.messaging",
  })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(serviceAccount.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt()
    .setExpirationTime("55m")
    .sign(privateKey);

  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });

  if (!response.ok) {
    throw new Error(
      `OAuth Google gagal (${response.status}): ${await response.text()}`,
    );
  }
  const payload = await response.json();
  return payload.access_token as string;
}

async function sendToToken(
  accessToken: string,
  projectId: string,
  token: string,
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<{ ok: true } | { ok: false; invalid: boolean; error: string }> {
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: {
          token,
          notification: { title, body },
          data,
          android: {
            priority: "high",
            notification: {
              channel_id: "spending_alerts",
              icon: "ic_stat_duit",
              color: "#10B981",
              default_vibrate_timings: true,
            },
          },
        },
      }),
    },
  );

  if (response.ok) return { ok: true };

  const payload = await response.json().catch(() => ({}));
  const errorCode = payload?.error?.details?.[0]?.errorCode ??
    payload?.error?.status;
  const message = payload?.error?.message ?? `HTTP ${response.status}`;
  const invalid = errorCode === "UNREGISTERED" ||
    errorCode === "INVALID_ARGUMENT" || response.status === 404;
  return { ok: false, invalid, error: String(message) };
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return json({ error: "Gunakan POST." }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false },
  });

  let payload: Record<string, unknown> = {};
  try {
    payload = await request.json();
  } catch (_) {
    return json({ error: "Body harus JSON." }, 400);
  }

  const bearer = (request.headers.get("Authorization") ?? "")
    .replace(/^Bearer\s+/i, "")
    .trim();
  const webhookSecret = Deno.env.get("WEBHOOK_SECRET") ?? "";
  const isWebhook = payload.record != null;

  let userId: string | null = null;
  let month: string | null = null;

  if (isWebhook) {
    const providedSecret = request.headers.get("x-webhook-secret") ?? "";
    const authorized = (webhookSecret.length > 0 &&
      providedSecret === webhookSecret) ||
      (bearer.length > 0 && bearer === serviceRoleKey);
    if (!authorized) {
      return json({ error: "Webhook tidak terautentikasi." }, 401);
    }
    const record = payload.record as Record<string, unknown>;
    if (record.type !== "expense") {
      return json({ status: "ignored", reason: "bukan pengeluaran" });
    }
    const recordUser = record.user_id;
    if (typeof recordUser !== "string" || recordUser.length === 0) {
      return json({ error: "record.user_id tidak ada." }, 400);
    }
    userId = recordUser;
    month = normalizeMonth(record.occurred_on) ??
      normalizeMonth(payload.month);
  } else {
    if (bearer.length === 0) {
      return json({ error: "Token pengguna tidak ada." }, 401);
    }
    const { data, error } = await admin.auth.getUser(bearer);
    if (error || !data.user) {
      return json({ error: "Token pengguna tidak valid." }, 401);
    }
    userId = data.user.id;
    // Waktu lokal Jakarta (UTC+7) untuk fallback bulan berjalan.
    const jakartaNow = new Date(Date.now() + 7 * 60 * 60 * 1000);
    month = normalizeMonth(payload.month) ??
      normalizeMonth(jakartaNow.toISOString());
  }

  if (!userId || !month) {
    return json({ error: "Bulan tidak valid." }, 400);
  }

  const previous = addMonth(month, -1);
  const next = addMonth(month, 1);

  const { data: rows, error: totalError } = await admin
    .from("transactions")
    .select("amount, type")
    .eq("user_id", userId)
    .gte("occurred_on", month)
    .lt("occurred_on", next);

  if (totalError) {
    return json({ error: totalError.message }, 500);
  }

  let total = 0;
  for (const row of rows ?? []) {
    if (row.type === "expense") total += Number(row.amount ?? 0);
  }

  const { data: previousRows, error: previousError } = await admin
    .from("transactions")
    .select("amount, type")
    .eq("user_id", userId)
    .gte("occurred_on", previous)
    .lt("occurred_on", month);

  if (previousError) {
    return json({ error: previousError.message }, 500);
  }

  let previousTotal = 0;
  for (const row of previousRows ?? []) {
    if (row.type === "expense") previousTotal += Number(row.amount ?? 0);
  }

  if (previousTotal <= 0) {
    return json({
      status: "skipped",
      reason: "belum ada pengeluaran bulan sebelumnya",
      total,
      previous_total: previousTotal,
    });
  }
  if (total <= previousTotal) {
    return json({
      status: "below_threshold",
      total,
      previous_total: previousTotal,
    });
  }

  const { data: existing } = await admin
    .from("notification_log")
    .select("id")
    .eq("user_id", userId)
    .eq("month", month)
    .eq("kind", "threshold")
    .maybeSingle();

  if (existing) {
    return json({ status: "already_sent", total, previous_total: previousTotal });
  }

  const { data: devices, error: deviceError } = await admin
    .from("devices")
    .select("fcm_token")
    .eq("user_id", userId);

  if (deviceError) {
    return json({ error: deviceError.message }, 500);
  }

  const tokens = (devices ?? [])
    .map((device) => device.fcm_token)
    .filter((token): token is string =>
      typeof token === "string" && token.length > 0
    );
  if (tokens.length === 0) {
    return json({ status: "no_device", total, previous_total: previousTotal });
  }

  const rawServiceAccount = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!rawServiceAccount) {
    return json({
      status: "fcm_not_configured",
      total,
      previous_total: previousTotal,
    });
  }

  let serviceAccount: ServiceAccount;
  try {
    serviceAccount = JSON.parse(rawServiceAccount);
  } catch (_) {
    return json({ error: "FCM_SERVICE_ACCOUNT bukan JSON valid." }, 500);
  }

  const accessToken = await getAccessToken(serviceAccount);
  const title = "Pengeluaran bulan ini naik";
  const message =
    `Pengeluaran ${formatMonth(month)} sudah ${rupiah(total)}, lebih tinggi ` +
    `dari ${formatMonth(previous)} (${rupiah(previousTotal)}).`;

  const invalidTokens: string[] = [];
  let sent = 0;
  const failures: string[] = [];

  for (const token of tokens) {
    try {
      const result = await sendToToken(
        accessToken,
        serviceAccount.project_id,
        token,
        title,
        message,
        { month, kind: "threshold" },
      );
      if (result.ok) {
        sent += 1;
      } else {
        failures.push(result.error);
        if (result.invalid) invalidTokens.push(token);
      }
    } catch (error) {
      failures.push(String(error));
    }
  }

  if (invalidTokens.length > 0) {
    await admin.from("devices").delete().in("fcm_token", invalidTokens);
  }

  if (sent > 0) {
    await admin.from("notification_log").upsert(
      {
        user_id: userId,
        month,
        kind: "threshold",
        total,
        previous_total: previousTotal,
      },
      { onConflict: "user_id,month,kind", ignoreDuplicates: true },
    );
  }

  return json({
    status: sent > 0 ? "sent" : "failed",
    sent,
    failed: failures.length,
    failures,
    total,
    previous_total: previousTotal,
  });
});
