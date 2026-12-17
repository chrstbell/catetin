// Web Push (RFC 8291 + RFC 8188 aes128gcm) untuk Edge Function Catetin.
//
// Sengaja tidak memakai library npm supaya ringan dan bisa dipakai di
// Supabase Edge Runtime (Deno) maupun diuji dengan WebCrypto standar.

export type WebPushSubscription = {
  endpoint: string;
  keys: {
    p256dh: string;
    auth: string;
  };
};

export type VapidConfig = {
  publicKey: string;
  privateKey: string;
  subject: string;
};

export type WebPushResult =
  | { ok: true }
  | { ok: false; invalid: boolean; error: string };

const encoder = new TextEncoder();

function concatBytes(...parts: Uint8Array[]): Uint8Array {
  const total = parts.reduce((sum, part) => sum + part.length, 0);
  const result = new Uint8Array(total);
  let offset = 0;
  for (const part of parts) {
    result.set(part, offset);
    offset += part.length;
  }
  return result;
}

export function base64UrlToBytes(value: string): Uint8Array {
  const normalized = value
    .replace(/-/g, "+")
    .replace(/_/g, "/")
    .padEnd(Math.ceil(value.length / 4) * 4, "=");
  const binary = atob(normalized);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes;
}

export function bytesToBase64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

async function hkdf(
  ikm: Uint8Array,
  salt: Uint8Array,
  info: Uint8Array,
  length: number,
): Promise<Uint8Array> {
  const key = await crypto.subtle.importKey(
    "raw",
    ikm,
    "HKDF",
    false,
    ["deriveBits"],
  );
  const bits = await crypto.subtle.deriveBits(
    { name: "HKDF", hash: "SHA-256", salt, info },
    key,
    length * 8,
  );
  return new Uint8Array(bits);
}

/**
 * Mengenkripsi payload JSON menjadi body `aes128gcm` sesuai RFC 8291.
 * `p256dh` adalah kunci publik P-256 uncompressed milik browser (65 byte),
 * `authSecret` adalah 16 byte rahasia auth dari subscription.
 */
export async function encryptWebPushPayload(
  payload: string,
  p256dh: string,
  authSecret: string,
): Promise<Uint8Array> {
  const uaPublicBytes = base64UrlToBytes(p256dh);
  if (uaPublicBytes.length !== 65 || uaPublicBytes[0] !== 0x04) {
    throw new Error("Kunci p256dh subscription tidak valid.");
  }
  const authBytes = base64UrlToBytes(authSecret);
  if (authBytes.length !== 16) {
    throw new Error("Kunci auth subscription tidak valid.");
  }

  const uaPublicKey = await crypto.subtle.importKey(
    "raw",
    uaPublicBytes,
    { name: "ECDH", namedCurve: "P-256" },
    false,
    [],
  );
  const serverKeys = await crypto.subtle.generateKey(
    { name: "ECDH", namedCurve: "P-256" },
    true,
    ["deriveBits"],
  );
  const serverPublicBytes = new Uint8Array(
    await crypto.subtle.exportKey("raw", serverKeys.publicKey),
  );
  const sharedSecret = new Uint8Array(
    await crypto.subtle.deriveBits(
      { name: "ECDH", public: uaPublicKey },
      serverKeys.privateKey,
      256,
    ),
  );

  // RFC 8291 bagian 3.3: turunkan IKM dari ECDH + auth_secret.
  const keyInfo = concatBytes(
    encoder.encode("WebPush: info\0"),
    uaPublicBytes,
    serverPublicBytes,
  );
  const ikm = await hkdf(sharedSecret, authBytes, keyInfo, 32);

  // RFC 8188: turunkan CEK & NONCE dari IKM + salt acak.
  const salt = crypto.getRandomValues(new Uint8Array(16));
  const cek = await hkdf(
    ikm,
    salt,
    encoder.encode("Content-Encoding: aes128gcm\0"),
    16,
  );
  const nonce = await hkdf(
    ikm,
    salt,
    encoder.encode("Content-Encoding: nonce\0"),
    12,
  );
  const aesKey = await crypto.subtle.importKey(
    "raw",
    cek,
    "AES-GCM",
    false,
    ["encrypt"],
  );
  const plaintext = concatBytes(
    encoder.encode(payload),
    new Uint8Array([0x02]),
  );
  const ciphertext = new Uint8Array(
    await crypto.subtle.encrypt(
      { name: "AES-GCM", iv: nonce, tagLength: 128 },
      aesKey,
      plaintext,
    ),
  );

  // Header aes128gcm: salt (16) | rs (4) | idlen (1) | keyid (65).
  const recordSize = 4096;
  const header = new Uint8Array(21 + serverPublicBytes.length);
  header.set(salt, 0);
  const view = new DataView(header.buffer);
  view.setUint32(16, recordSize, false);
  header[20] = serverPublicBytes.length;
  header.set(serverPublicBytes, 21);
  return concatBytes(header, ciphertext);
}

async function createVapidHeaders(
  endpoint: string,
  vapid: VapidConfig,
  now = Date.now(),
): Promise<Record<string, string>> {
  const publicBytes = base64UrlToBytes(vapid.publicKey);
  const privateBytes = base64UrlToBytes(vapid.privateKey);
  if (publicBytes.length !== 65 || publicBytes[0] !== 0x04) {
    throw new Error("VAPID_PUBLIC_KEY harus berupa kunci publik P-256 65 byte.");
  }
  if (privateBytes.length !== 32) {
    throw new Error("VAPID_PRIVATE_KEY harus berupa kunci privat P-256 32 byte.");
  }

  const jwk: JsonWebKey = {
    kty: "EC",
    crv: "P-256",
    x: bytesToBase64Url(publicBytes.slice(1, 33)),
    y: bytesToBase64Url(publicBytes.slice(33, 65)),
    d: bytesToBase64Url(privateBytes),
    ext: false,
  };
  const key = await crypto.subtle.importKey(
    "jwk",
    jwk,
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );

  const header = { typ: "JWT", alg: "ES256" };
  const payload = {
    aud: new URL(endpoint).origin,
    exp: Math.floor(now / 1000) + 12 * 60 * 60,
    sub: vapid.subject,
  };
  const unsigned = `${bytesToBase64Url(encoder.encode(JSON.stringify(header)))}.${bytesToBase64Url(encoder.encode(JSON.stringify(payload)))}`;
  const signature = new Uint8Array(
    await crypto.subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      key,
      encoder.encode(unsigned),
    ),
  );
  const jwt = `${unsigned}.${bytesToBase64Url(signature)}`;
  return {
    Authorization: `vapid t=${jwt}, k=${bytesToBase64Url(publicBytes)}`,
  };
}

export function parseWebPushToken(token: string): WebPushSubscription | null {
  if (!token.startsWith("webpush:")) return null;
  try {
    const data = JSON.parse(token.slice("webpush:".length));
    const endpoint = typeof data?.endpoint === "string" ? data.endpoint : "";
    const p256dh = typeof data?.keys?.p256dh === "string"
      ? data.keys.p256dh
      : "";
    const auth = typeof data?.keys?.auth === "string" ? data.keys.auth : "";
    if (!endpoint || !p256dh || !auth) return null;
    return { endpoint, keys: { p256dh, auth } };
  } catch (_) {
    return null;
  }
}

export async function sendWebPush(
  subscription: WebPushSubscription,
  message: {
    title: string;
    body: string;
    data?: Record<string, string>;
  },
  vapid: VapidConfig,
): Promise<WebPushResult> {
  try {
    const payload = JSON.stringify({
      title: message.title,
      body: message.body,
      data: message.data ?? {},
    });
    const body = await encryptWebPushPayload(
      payload,
      subscription.keys.p256dh,
      subscription.keys.auth,
    );
    const authHeaders = await createVapidHeaders(subscription.endpoint, vapid);
    const response = await fetch(subscription.endpoint, {
      method: "POST",
      headers: {
        ...authHeaders,
        "TTL": "86400",
        "Urgency": "high",
        "Content-Encoding": "aes128gcm",
        "Content-Type": "application/octet-stream",
      },
      body,
    });
    if (response.ok) return { ok: true };
    const detail = (await response.text().catch(() => "")).slice(0, 200);
    const invalid = response.status === 404 || response.status === 410;
    return {
      ok: false,
      invalid,
      error: `Web Push HTTP ${response.status}${detail ? `: ${detail}` : ""}`,
    };
  } catch (error) {
    return { ok: false, invalid: false, error: String(error) };
  }
}
