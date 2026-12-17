// Supabase Edge Function: notify-threshold
//
// Dipanggil aplikasi setelah menyimpan pengeluaran (atau lewat Database Webhook
// pada tabel transactions). Fungsi ini mengirim notifikasi:
//   1. "Pengeluaran bulan ini naik" — saat total pengeluaran bulan berjalan
//      sudah melewati total bulan sebelumnya.
//   2. "Budget bulan ini hampir habis" — saat pengeluaran mencapai 80% dari
//      batas pengeluaran bulanan (monthly_goals.spending_budget), lengkap
//      dengan sisa rupiahnya.
//
// Tiap jenis notifikasi dikirim sekali per bulan per pengguna (dicatat di
// notification_log) ke perangkat Android (FCM) dan perangkat web/PWA
// (Web Push, subscription disimpan di tabel devices dengan platform 'web').
//
// Environment yang dibutuhkan (otomatis tersedia di Supabase):
//   SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, SUPABASE_ANON_KEY
// Tambahan:
//   FCM_SERVICE_ACCOUNT  = isi file service account Firebase (JSON satu baris)
//   VAPID_PUBLIC_KEY     = kunci publik VAPID (base64url)
//   VAPID_PRIVATE_KEY    = kunci privat VAPID (base64url)
//   VAPID_SUBJECT        = opsional, default URL repo Catetin
//   WEBHOOK_SECRET       = opsional, untuk menerima payload Database Webhook
//
// Deploy: supabase functions deploy notify-threshold

import {
  createClient,
  type SupabaseClient,
} from "npm:@supabase/supabase-js@2";
import { SignJWT, importPKCS8 } from "npm:jose@5";

import {
  parseWebPushToken,
  sendWebPush,
  type VapidConfig,
  type WebPushSubscription,
} from "./web_push.ts";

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

const WEB_PUSH_PREFIX = "webpush:";
const BUDGET_ALERT_RATIO = 0.8;
const DEFAULT_VAPID_SUBJECT = "https://github.com/chrstbell/catetin";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

type NotificationKind = "threshold" | "budget";

type NotificationMessage = {
  kind: NotificationKind;
  title: string;
  body: string;
  data: Record<string, string>;
  total: number;
  previousTotal: number;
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

async function sumExpenses(
  admin: SupabaseClient,
  userId: string,
  start: string,
  end: string,
): Promise<{ total: number; error: string | null }> {
  const { data, error } = await admin
    .from("transactions")
    .select("amount, type")
    .eq("user_id", userId)
    .gte("occurred_on", start)
    .lt("occurred_on", end);
  if (error) return { total: 0, error: error.message };
  let total = 0;
  for (const row of data ?? []) {
    if (row.type === "expense") total += Number(row.amount ?? 0);
  }
  return { total, error: null };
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

  const currentTotals = await sumExpenses(admin, userId, month, next);
  if (currentTotals.error) {
    return json({ error: currentTotals.error }, 500);
  }
  const previousTotals = await sumExpenses(admin, userId, previous, month);
  if (previousTotals.error) {
    return json({ error: previousTotals.error }, 500);
  }
  const total = currentTotals.total;
  const previousTotal = previousTotals.total;

  const { data: goal, error: goalError } = await admin
    .from("monthly_goals")
    .select("spending_budget")
    .eq("user_id", userId)
    .eq("month", month)
    .maybeSingle();
  if (goalError) {
    return json({ error: goalError.message }, 500);
  }
  const budget = Number(goal?.spending_budget ?? 0);

  const messages: NotificationMessage[] = [];

  if (previousTotal > 0 && total > previousTotal) {
    messages.push({
      kind: "threshold",
      title: "Pengeluaran bulan ini naik",
      body:
        `Pengeluaran ${formatMonth(month)} sudah ${rupiah(total)}, lebih tinggi ` +
        `dari ${formatMonth(previous)} (${rupiah(previousTotal)}).`,
      data: { month, kind: "threshold" },
      total,
      previousTotal,
    });
  }

  if (budget > 0 && total >= budget * BUDGET_ALERT_RATIO) {
    const remaining = Math.max(budget - total, 0);
    const title = remaining > 0
      ? "Budget bulan ini hampir habis"
      : "Budget bulan ini terlewati";
    const body = remaining > 0
      ? `Pengeluaran ${formatMonth(month)} sudah ${rupiah(total)} dari batas ${rupiah(budget)}. Sisa ${rupiah(remaining)} lagi.`
      : `Pengeluaran ${formatMonth(month)} sudah ${rupiah(total)}, melewati batas ${rupiah(budget)}.`;
    messages.push({
      kind: "budget",
      title,
      body,
      data: { month, kind: "budget" },
      total,
      previousTotal: budget,
    });
  }

  if (messages.length === 0) {
    return json({
      status: previousTotal <= 0
        ? "skipped"
        : total <= previousTotal
        ? "below_threshold"
        : "below_budget",
      reason: previousTotal <= 0
        ? "belum ada pengeluaran bulan sebelumnya"
        : undefined,
      total,
      previous_total: previousTotal,
      budget,
    });
  }

  const { data: existingLogs, error: logError } = await admin
    .from("notification_log")
    .select("kind")
    .eq("user_id", userId)
    .eq("month", month)
    .in("kind", messages.map((message) => message.kind));

  if (logError) {
    return json({ error: logError.message }, 500);
  }
  const sentKinds = new Set(
    (existingLogs ?? []).map((row) => String(row.kind)),
  );
  const pending = messages.filter((message) => !sentKinds.has(message.kind));

  if (pending.length === 0) {
    return json({
      status: "already_sent",
      total,
      previous_total: previousTotal,
      budget,
    });
  }

  const { data: devices, error: deviceError } = await admin
    .from("devices")
    .select("fcm_token, platform")
    .eq("user_id", userId);

  if (deviceError) {
    return json({ error: deviceError.message }, 500);
  }

  const fcmTokens: string[] = [];
  const webSubscriptions: Array<{
    token: string;
    subscription: WebPushSubscription;
  }> = [];
  for (const device of devices ?? []) {
    const token = typeof device.fcm_token === "string" ? device.fcm_token : "";
    if (!token) continue;
    if (device.platform === "web" || token.startsWith(WEB_PUSH_PREFIX)) {
      const subscription = parseWebPushToken(token);
      if (subscription) {
        webSubscriptions.push({ token, subscription });
      }
    } else {
      fcmTokens.push(token);
    }
  }

  if (fcmTokens.length === 0 && webSubscriptions.length === 0) {
    return json({
      status: "no_device",
      total,
      previous_total: previousTotal,
      budget,
    });
  }

  let fcmAccessToken: string | null = null;
  let fcmProjectId: string | null = null;
  let fcmConfigError: string | null = null;
  if (fcmTokens.length > 0) {
    const rawServiceAccount = Deno.env.get("FCM_SERVICE_ACCOUNT");
    if (!rawServiceAccount) {
      fcmConfigError = "FCM_SERVICE_ACCOUNT belum diatur.";
    } else {
      try {
        const serviceAccount = JSON.parse(rawServiceAccount) as ServiceAccount;
        fcmProjectId = serviceAccount.project_id;
        fcmAccessToken = await getAccessToken(serviceAccount);
      } catch (error) {
        fcmConfigError = `Konfigurasi FCM gagal: ${String(error)}`;
      }
    }
  }

  const vapidPublicKey = Deno.env.get("VAPID_PUBLIC_KEY") ?? "";
  const vapidPrivateKey = Deno.env.get("VAPID_PRIVATE_KEY") ?? "";
  const vapidSubject = Deno.env.get("VAPID_SUBJECT") ?? DEFAULT_VAPID_SUBJECT;
  const vapid: VapidConfig | null = vapidPublicKey && vapidPrivateKey
    ? {
      publicKey: vapidPublicKey,
      privateKey: vapidPrivateKey,
      subject: vapidSubject,
    }
    : null;

  const invalidFcmTokens = new Set<string>();
  const invalidWebTokens = new Set<string>();
  const failures: string[] = [];
  const sentMessages: NotificationMessage[] = [];
  let sentFcm = 0;
  let sentWeb = 0;

  for (const message of pending) {
    let messageSent = 0;

    if (fcmTokens.length > 0) {
      if (fcmAccessToken && fcmProjectId) {
        for (const token of fcmTokens) {
          try {
            const result = await sendToToken(
              fcmAccessToken,
              fcmProjectId,
              token,
              message.title,
              message.body,
              message.data,
            );
            if (result.ok) {
              sentFcm += 1;
              messageSent += 1;
            } else {
              failures.push(result.error);
              if (result.invalid) invalidFcmTokens.add(token);
            }
          } catch (error) {
            failures.push(String(error));
          }
        }
      } else if (fcmConfigError) {
        failures.push(fcmConfigError);
      }
    }

    if (webSubscriptions.length > 0) {
      if (!vapid) {
        failures.push("VAPID_PUBLIC_KEY/VAPID_PRIVATE_KEY belum diatur.");
      } else {
        for (const item of webSubscriptions) {
          const result = await sendWebPush(item.subscription, message, vapid);
          if (result.ok) {
            sentWeb += 1;
            messageSent += 1;
          } else {
            failures.push(result.error);
            if (result.invalid) invalidWebTokens.add(item.token);
          }
        }
      }
    }

    if (messageSent > 0) sentMessages.push(message);
  }

  if (invalidFcmTokens.size > 0) {
    await admin.from("devices").delete().in("fcm_token", [...invalidFcmTokens]);
  }
  if (invalidWebTokens.size > 0) {
    await admin.from("devices").delete().in("fcm_token", [...invalidWebTokens]);
  }

  if (sentMessages.length > 0) {
    await admin.from("notification_log").upsert(
      sentMessages.map((message) => ({
        user_id: userId,
        month,
        kind: message.kind,
        total: message.total,
        previous_total: message.previousTotal,
      })),
      { onConflict: "user_id,month,kind", ignoreDuplicates: true },
    );
  }

  return json({
    status: sentMessages.length > 0 ? "sent" : "failed",
    sent: sentFcm + sentWeb,
    sent_fcm: sentFcm,
    sent_web: sentWeb,
    kinds: sentMessages.map((message) => message.kind),
    failed: failures.length,
    failures,
    total,
    previous_total: previousTotal,
    budget,
  });
});
