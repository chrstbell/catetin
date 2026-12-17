// Pemeriksa pembaruan aplikasi.
//
// Di Android memakai unduhan APK langsung; di web memakai versi stub karena
// pembaruan ditangani otomatis oleh service worker PWA.
export 'app_update_info.dart';
export 'update_service_stub.dart'
    if (dart.library.io) 'update_service_io.dart';
