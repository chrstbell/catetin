import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../data/models/category.dart';
import '../../data/models/txn.dart';
import 'category_avatar.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.txn,
    required this.category,
    this.onTap,
  });

  final Txn txn;
  final Category? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = category?.name ?? 'Tanpa kategori';
    final note = txn.note;
    final subtitle = <String>[
      if (txn.isPending) 'Menunggu koneksi',
      if (note != null && note.trim().isNotEmpty) note.trim(),
    ].join(' • ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            CategoryAvatar(
              icon: category?.icon ?? 'more_horiz',
              color: category?.color ?? '#64748B',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (txn.isPending) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              txn.isExpense
                  ? '-${formatRupiah(txn.amount)}'
                  : '+${formatRupiah(txn.amount)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: txn.isExpense
                    ? theme.colorScheme.onSurface
                    : const Color(0xFF16A34A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
