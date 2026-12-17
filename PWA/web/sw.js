// Service worker khusus Catetin PWA.
//
// Tugasnya:
// - Menyimpan "kerangka" aplikasi supaya Catetin tetap bisa dibuka saat offline.
// - Berkas inti (index, bootstrap, main.dart.js) diambil network-first supaya
//   pembaruan langsung terlihat saat online.
// - Aset lain (canvaskit, font, ikon, gambar) cache-first lalu diperbarui di
//   latar belakang.
//
// __BUILD_ID__ diganti dengan hash commit saat deploy (lihat
// .github/workflows/web.yml) supaya cache lama otomatis dibersihkan.
const BUILD_ID = '__BUILD_ID__';
const CACHE_PREFIX = 'catetin-pwa-';
const CACHE_NAME = CACHE_PREFIX + BUILD_ID;
const SCOPE = self.registration.scope;
// `registration.scope` berupa URL lengkap; path-nya yang dipakai untuk
// mencocokkan permintaan.
const SCOPE_PATH = new URL(SCOPE).pathname;

// Flutter memilih varian CanvasKit menurut mesin browser: Chromium (Chrome,
// Edge, dll.) memakai folder `chromium/`, Safari/Firefox memakai versi penuh.
const IS_CHROMIUM = /(Chrome|Chromium|Edg)\/\d/.test(navigator.userAgent);

const SHELL = [
  '',
  'index.html',
  'flutter_bootstrap.js',
  'push_bridge.js',
  'main.dart.js',
  'manifest.json',
  'favicon.png',
  'version.json',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
  'icons/Icon-maskable-192.png',
  'icons/Icon-maskable-512.png',
  'icons/apple-touch-icon.png',
  // Font dan aset yang dipakai saat aplikasi pertama kali dibuka.
  'assets/FontManifest.json',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/fonts/MaterialIcons-Regular.otf',
  'assets/fonts/fallback/Roboto-Regular.ttf',
  'assets/assets/fonts/poppins/Poppins-Regular.ttf',
  'assets/assets/fonts/poppins/Poppins-Medium.ttf',
  'assets/assets/fonts/poppins/Poppins-SemiBold.ttf',
  'assets/assets/fonts/poppins/Poppins-Bold.ttf',
  'assets/assets/fonts/poppins/Poppins-ExtraBold.ttf',
  'assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
  'assets/assets/branding/catetin_icon.png',
  'assets/assets/branding/catetin_logo.png',
  // Mesin render Flutter Web (CanvasKit) supaya tetap tampil saat offline.
  ...(IS_CHROMIUM
    ? ['canvaskit/chromium/canvaskit.js', 'canvaskit/chromium/canvaskit.wasm']
    : ['canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm']),
];

// Berkas yang selalu dicoba diambil dari jaringan dulu.
const CORE = new Set([
  '',
  'index.html',
  'flutter_bootstrap.js',
  'push_bridge.js',
  'main.dart.js',
  'version.json',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
]);

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      await Promise.allSettled(
        SHELL.map((path) =>
          cache.add(
            new Request(new URL(path, SCOPE).href, { cache: 'reload' }),
          ),
        ),
      );
      await self.skipWaiting();
    })(),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((key) => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
          .map((key) => caches.delete(key)),
      );
      await self.clients.claim();
    })(),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  if (!url.pathname.startsWith(SCOPE_PATH)) return;

  if (request.mode === 'navigate') {
    event.respondWith(handleNavigate(request));
    return;
  }

  const relative = url.pathname.slice(SCOPE_PATH.length);
  if (CORE.has(relative)) {
    event.respondWith(networkFirst(request));
    return;
  }

  const network = fetch(request).then(async (response) => {
    if (response && response.ok && response.type === 'basic') {
      const cache = await caches.open(CACHE_NAME);
      await cache.put(request, response.clone());
    }
    return response;
  });
  event.waitUntil(network.then(() => undefined).catch(() => undefined));
  event.respondWith(
    (async () => {
      const cached = await caches.match(request);
      if (cached) return cached;
      try {
        return await network;
      } catch (_) {
        return Response.error();
      }
    })(),
  );
});

// ---------------------------------------------------------------------------
// Web Push: terima notifikasi dari Edge Function notify-threshold walaupun
// PWA sedang tertutup, lalu buka/fokuskan aplikasi saat notifikasi ditekan.
// ---------------------------------------------------------------------------
self.addEventListener('push', (event) => {
  let payload = { title: 'Catetin', body: '', data: {} };
  if (event.data) {
    try {
      const parsed = event.data.json();
      if (parsed && typeof parsed === 'object') {
        payload = { ...payload, ...parsed };
      }
    } catch (_) {
      payload.body = event.data.text();
    }
  }
  const kind = payload.data && payload.data.kind ? payload.data.kind : 'umum';
  const title = payload.title || 'Catetin';
  const options = {
    body: payload.body || 'Ada pengingat baru dari Catetin.',
    icon: new URL('icons/Icon-192.png', SCOPE).href,
    badge: new URL('icons/Icon-192.png', SCOPE).href,
    lang: 'id',
    tag: `catetin-${kind}`,
    renotify: true,
    data: payload.data || {},
  };
  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    (async () => {
      const clients = await self.clients.matchAll({
        type: 'window',
        includeUncontrolled: true,
      });
      for (const client of clients) {
        if ('focus' in client) {
          await client.focus();
          return;
        }
      }
      if (self.clients.openWindow) {
        await self.clients.openWindow(SCOPE);
      }
    })(),
  );
});

async function handleNavigate(request) {
  const cacheKey = new URL('index.html', SCOPE).href;
  try {
    const response = await fetch(request);
    if (response && response.ok) {
      const cache = await caches.open(CACHE_NAME);
      // Simpan tanpa query (?code=...) supaya tetap bisa jadi cadangan offline.
      await cache.put(cacheKey, response.clone());
    }
    return response;
  } catch (_) {
    const cache = await caches.open(CACHE_NAME);
    const cached =
      (await cache.match(cacheKey)) || (await cache.match(SCOPE));
    return cached || Response.error();
  }
}

async function networkFirst(request) {
  try {
    const response = await fetch(request);
    if (response && response.ok) {
      const cache = await caches.open(CACHE_NAME);
      await cache.put(request, response.clone());
    }
    return response;
  } catch (_) {
    const cached = await caches.match(request, { ignoreSearch: true });
    if (cached) return cached;
    throw _;
  }
}
