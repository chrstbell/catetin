// Layanan PWA (pasang ke layar utama, mode standalone, reload pembaruan).
export 'pwa_service_stub.dart'
    if (dart.library.js_interop) 'pwa_service_web.dart';
