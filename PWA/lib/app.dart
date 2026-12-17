import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_router.dart';
import 'core/app_theme.dart';
import 'core/dynamic_palette.dart';
import 'providers/app_providers.dart';

class CatetinApp extends ConsumerWidget {
  const CatetinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    // Mode "Ikuti sistem" memakai warna Material You dari wallpaper HP.
    // Mode Terang/Gelap tetap memakai palet biru khas aplikasi.
    final followSystemColors = themeMode == ThemeMode.system;
    final systemPalette = followSystemColors
        ? ref.watch(systemPaletteProvider).value
        : null;

    return MaterialApp.router(
      title: 'Catetin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(dynamicScheme: systemPalette?.light),
      darkTheme: AppTheme.dark(dynamicScheme: systemPalette?.dark),
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        if (!kIsWeb || child == null) return child ?? const SizedBox.shrink();
        // Di layar lebar (browser desktop/tablet), jaga proporsi aplikasi
        // ponsel dengan kolom di tengah maksimal 560dp.
        final theme = Theme.of(context);
        return ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox.expand(child: child),
            ),
          ),
        );
      },
    );
  }
}
