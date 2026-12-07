import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/category_icons.dart';

/// Kotak warna ceria untuk ikon kategori, seperti kartu pelajaran di buku anak.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  final String icon;
  final String color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint = colorFromHex(color);
    final foreground = tint.computeLuminance() > 0.55
        ? AppPalette.ink
        : Colors.white;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Icon(iconForCategory(icon), color: foreground, size: size * 0.5),
    );
  }
}
