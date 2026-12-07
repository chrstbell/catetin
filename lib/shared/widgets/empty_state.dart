import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: compact ? 20 : 36,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: compact ? 58 : 74,
                height: compact ? 58 : 74,
                decoration: BoxDecoration(
                  color: AppPalette.mintSoft,
                  borderRadius: BorderRadius.circular(compact ? 20 : 26),
                ),
                child: Icon(
                  icon,
                  color: AppPalette.mintInk,
                  size: compact ? 26 : 34,
                ),
              ),
              Positioned(
                right: -8,
                top: -8,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: compact ? 16 : 20,
                  color: AppPalette.lemon,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
