// Versi web tidak membaca penyimpanan perangkat; menu penyimpanan memang
// disembunyikan di web.
import 'storage_model.dart';

class StorageService {
  const StorageService._();

  static Future<AppStorageInfo> measure() async =>
      const AppStorageInfo.empty();

  static Future<int> clearCache() async => 0;

  static Future<bool> clearData() async => false;
}
