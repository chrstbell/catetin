{{flutter_js}}
{{flutter_build_config}}

// Service worker didaftarkan sendiri oleh web/index.html (web/sw.js),
// jadi di sini cukup memuat aplikasi tanpa service worker bawaan Flutter.
_flutter.loader.load();
