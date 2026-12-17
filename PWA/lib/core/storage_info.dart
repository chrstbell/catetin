// Ukuran penyimpanan aplikasi: model lintas platform + layanan pembacanya.
export 'storage_model.dart';
export 'storage_service_stub.dart'
    if (dart.library.io) 'storage_service_io.dart';
