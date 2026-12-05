import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/month_utils.dart';
import '../local/pending_store.dart';
import '../models/txn.dart';

class TransactionRepository {
  TransactionRepository(this._client, this._pending);

  final SupabaseClient _client;
  final PendingStore _pending;
  static const _uuid = Uuid();

  Future<bool> isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  Future<List<Txn>> fetchMonth(DateTime month) async {
    final start = monthStart(month);
    final end = addMonths(start, 1);
    final rows = await _client
        .from('transactions')
        .select()
        .gte('occurred_on', dbDate(start))
        .lt('occurred_on', dbDate(end))
        .order('occurred_on', ascending: false)
        .order('created_at', ascending: false);
    final items = rows.map(Txn.fromMap).toList();
    items.addAll(
      _pending.loadAll().where((txn) => isSameMonth(txn.occurredOn, start)),
    );
    items.sort(_sortDescending);
    return items;
  }

  /// Dipakai untuk grafik tren (tanpa data pending).
  Future<List<Txn>> fetchRange(DateTime startMonth, DateTime endMonth) async {
    final rows = await _client
        .from('transactions')
        .select()
        .gte('occurred_on', dbDate(monthStart(startMonth)))
        .lt('occurred_on', dbDate(addMonths(monthStart(endMonth), 1)))
        .order('occurred_on', ascending: true);
    return rows.map(Txn.fromMap).toList();
  }

  Future<List<DateTime>> availableMonths() async {
    final months = <DateTime>{};
    try {
      final result = await _client.rpc('available_months');
      if (result is List) {
        for (final item in result) {
          if (item is Map) {
            final parsed = parseDbDate(item['month']);
            if (parsed != null) months.add(monthStart(parsed));
          }
        }
      }
    } catch (_) {
      // RPC belum terpasang — pakai data pending dan bulan berjalan saja.
    }
    for (final txn in _pending.loadAll()) {
      months.add(monthStart(txn.occurredOn));
    }
    final list = months.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  Future<Txn> create({
    required String type,
    required double amount,
    String? categoryId,
    String? note,
    required DateTime occurredOn,
  }) async {
    final txn = Txn(
      id: _uuid.v4(),
      categoryId: categoryId,
      type: type,
      amount: amount,
      note: note,
      occurredOn: dateOnly(occurredOn),
      createdAt: DateTime.now(),
    );
    return _saveNew(txn);
  }

  Future<Txn> _saveNew(Txn txn) async {
    if (await isOnline()) {
      try {
        await _client.from('transactions').insert(txn.toInsertMap());
        if (txn.isExpense) unawaited(_notifyThreshold(txn.occurredOn));
        return txn;
      } on PostgrestException {
        rethrow;
      } catch (_) {
        // Jaringan bermasalah — simpan ke antrean lokal.
      }
    }
    final pending = txn.copyWith(isPending: true);
    await _pending.add(pending);
    return pending;
  }

  Future<Txn> update(Txn txn) async {
    if (txn.isPending) {
      final updated = txn.copyWith(isPending: true);
      await _pending.update(updated);
      return updated;
    }
    final payload = txn.toInsertMap()..remove('id');
    await _client.from('transactions').update(payload).eq('id', txn.id);
    if (txn.isExpense) unawaited(_notifyThreshold(txn.occurredOn));
    return txn;
  }

  Future<void> delete(Txn txn) async {
    if (txn.isPending) {
      await _pending.remove(txn.id);
      return;
    }
    await _client.from('transactions').delete().eq('id', txn.id);
  }

  /// Kirim antrean offline. Mengembalikan jumlah yang berhasil dikirim.
  Future<int> flushPending() async {
    if (!await isOnline()) return 0;
    final items = _pending.loadAll();
    if (items.isEmpty) return 0;

    var sent = 0;
    final monthsToNotify = <DateTime>{};
    for (final txn in items) {
      try {
        await _client
            .from('transactions')
            .upsert(txn.toInsertMap(), onConflict: 'id');
        await _pending.remove(txn.id);
        sent += 1;
        if (txn.isExpense) monthsToNotify.add(txn.occurredOn);
      } on PostgrestException catch (error) {
        if (error.code == '23505') {
          await _pending.remove(txn.id);
          continue;
        }
        // Data ditolak server — lewati supaya antrean lain tidak macet.
        continue;
      } catch (_) {
        break;
      }
    }
    for (final month in monthsToNotify) {
      unawaited(_notifyThreshold(month));
    }
    return sent;
  }

  Future<void> _notifyThreshold(DateTime month) async {
    try {
      await _client.functions.invoke(
        'notify-threshold',
        body: {'month': dbMonth(month)},
      );
    } catch (_) {
      // Edge Function opsional; notifikasi tetap bisa diatur dari dashboard.
    }
  }

  static int _sortDescending(Txn a, Txn b) {
    final byDate = b.occurredOn.compareTo(a.occurredOn);
    if (byDate != 0) return byDate;
    final aCreated = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bCreated = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bCreated.compareTo(aCreated);
  }
}
