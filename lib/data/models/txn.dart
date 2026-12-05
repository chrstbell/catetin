import '../../core/month_utils.dart';

/// Satu transaksi pemasukan/pengeluaran.
///
/// [isPending] hanya dipakai di sisi aplikasi: transaksi yang dibuat saat
/// offline disimpan di antrean lokal sampai berhasil dikirim ke Supabase.
class Txn {
  const Txn({
    required this.id,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.occurredOn,
    this.note,
    this.createdAt,
    this.isPending = false,
  });

  final String id;
  final String? categoryId;

  /// `expense` atau `income`.
  final String type;
  final double amount;
  final String? note;
  final DateTime occurredOn;
  final DateTime? createdAt;
  final bool isPending;

  bool get isExpense => type == 'expense';

  factory Txn.fromMap(Map<String, dynamic> map) {
    return Txn(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      type: (map['type'] ?? 'expense').toString(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      note: map['note'] as String?,
      occurredOn: parseDbDate(map['occurred_on']) ?? dateOnly(DateTime.now()),
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? ''),
      isPending: map['is_pending'] == true,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'id': id,
      if (categoryId != null) 'category_id': categoryId,
      'type': type,
      'amount': amount,
      'note': (note == null || note!.trim().isEmpty) ? null : note!.trim(),
      'occurred_on': dbDate(occurredOn),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      ...toInsertMap(),
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
      'is_pending': isPending,
    };
  }

  Txn copyWith({
    String? categoryId,
    bool clearCategory = false,
    String? type,
    double? amount,
    String? note,
    bool clearNote = false,
    DateTime? occurredOn,
    bool? isPending,
  }) {
    return Txn(
      id: id,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: clearNote ? null : (note ?? this.note),
      occurredOn: occurredOn ?? this.occurredOn,
      createdAt: createdAt,
      isPending: isPending ?? this.isPending,
    );
  }
}
