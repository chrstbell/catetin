// Layanan notifikasi push.
//
// Di Android/iOS memakai Firebase + notifikasi lokal; di web memakai stub
// (notifikasi web direncanakan menyusul).
export 'push_service_stub.dart'
    if (dart.library.io) 'push_service_io.dart';
