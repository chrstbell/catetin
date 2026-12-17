import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Palet terang & gelap yang diturunkan dari warna wallpaper perangkat.
class SystemPalette {
  const SystemPalette({required this.light, required this.dark});

  final ColorScheme light;
  final ColorScheme dark;
}

/// Null kalau perangkat belum mendukung Material You (Android < 12) atau
/// plugin tidak tersedia. Aplikasi lalu kembali ke palet biru bawaan.
final systemPaletteProvider = FutureProvider<SystemPalette?>((ref) async {
  try {
    final palette = await DynamicColorPlugin.getCorePalette();
    if (palette == null) return null;
    final seed = Color(palette.primary.get(40));
    return SystemPalette(
      light: ColorScheme.fromSeed(seedColor: seed),
      dark: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ),
    );
  } catch (_) {
    return null;
  }
});
