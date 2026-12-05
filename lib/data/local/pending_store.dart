import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/txn.dart';

/// Antrean transaksi yang dibuat saat offline.
///
/// Kunci penyimpanan dipisah per pengguna supaya transaksi milik satu akun
/// tidak pernah terkirim ke akun lain di perangkat yang sama.
class PendingStore {
  PendingStore(this._prefs, [this.userId]);

  static const String storagePrefix = 'pending_transactions_v1';

  final SharedPreferences _prefs;
  final String? userId;

  String? get _storageKey =>
      userId == null ? null : '${storagePrefix}_$userId';

  List<Txn> loadAll() {
    final key = _storageKey;
    if (key == null) return const [];
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Txn.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save(List<Txn> items) async {
    final key = _storageKey;
    if (key == null) return;
    final encoded = jsonEncode(items.map((txn) => txn.toJson()).toList());
    await _prefs.setString(key, encoded);
  }

  Future<void> add(Txn txn) async {
    final items = loadAll();
    final index = items.indexWhere((item) => item.id == txn.id);
    if (index >= 0) {
      items[index] = txn;
    } else {
      items.add(txn);
    }
    await _save(items);
  }

  Future<void> update(Txn txn) => add(txn);

  Future<void> remove(String id) async {
    final items = loadAll()..removeWhere((item) => item.id == id);
    await _save(items);
  }

  Future<void> clear() async {
    final key = _storageKey;
    if (key == null) return;
    await _prefs.remove(key);
  }

  int get count => loadAll().length;
}
