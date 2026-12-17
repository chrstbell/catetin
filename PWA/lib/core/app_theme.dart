import 'package:flutter/material.dart';

/// Palet baru: putih tulang yang sejuk, biru sebagai warna utama, lalu lilac,
/// mint, dan peach sebagai tiga warna pendukung yang serasi.
class AppPalette {
  const AppPalette._();

  // Kanvas
  static const Color bone = Color(0xFFF6F7FC);
  static const Color boneDeep = Color(0xFFECEFF9);
  static const Color card = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF0F1729);
  static const Color navySoft = Color(0xFF667085);
  static const Color line = Color(0xFFE6EAF5);

  // Biru utama
  static const Color blue = Color(0xFF3D6BF5);
  static const Color blueDark = Color(0xFF2447C9);
  static const Color blueInk = Color(0xFF1B3A8F);
  static const Color blueSoft = Color(0xFFDDE7FF);
  static const Color blueTint = Color(0xFFEDF2FF);

  // Tiga warna pendukung
  static const Color lilac = Color(0xFF8B7CF6);
  static const Color lilacInk = Color(0xFF4B3FA8);
  static const Color lilacSoft = Color(0xFFE9E5FF);

  static const Color mint = Color(0xFF2EC4A6);
  static const Color mintInk = Color(0xFF0E6B5A);
  static const Color mintSoft = Color(0xFFDCF7F0);

  static const Color peach = Color(0xFFFF9A6C);
  static const Color peachInk = Color(0xFF9A4A1E);
  static const Color peachSoft = Color(0xFFFFE8DC);

  // Aksen tambahan untuk variasi kategori
  static const Color lemon = Color(0xFFFFC94D);
  static const Color lemonInk = Color(0xFF7A5400);
  static const Color lemonSoft = Color(0xFFFFF1CE);
  static const Color pink = Color(0xFFF58AB4);
  static const Color pinkInk = Color(0xFF9C2B5B);
  static const Color pinkSoft = Color(0xFFFDE3EE);

  static const Color green = Color(0xFF1F9D6B);
  static const Color danger = Color(0xFFE5484D);
  static const Color dangerSoft = Color(0xFFFFE4E4);
  static const Color dangerInk = Color(0xFF8A1F23);

  // Mode gelap: biru malam yang tetap lembut, bukan hitam pekat.
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF141B2E);
  static const Color darkSurfaceHigh = Color(0xFF1B2440);
  static const Color darkLine = Color(0xFF2A3350);
  static const Color darkInk = Color(0xFFF2F5FF);
  static const Color darkInkSoft = Color(0xFF98A2C0);
  static const Color darkBlueSoft = Color(0xFF1E2B4D);
  static const Color darkBlueInk = Color(0xFFC9D8FF);

  // Nama lama dipertahankan sebagai alias agar seluruh layar ikut berubah
  // warna tanpa harus disentuh satu per satu.
  static const Color cream = bone;
  static const Color creamDeep = boneDeep;
  static const Color ink = navy;
  static const Color inkSoft = navySoft;
  static const Color coral = blue;
  static const Color coralDark = blueDark;
  static const Color coralSoft = blueSoft;
  static const Color sky = blue;
  static const Color skySoft = blueSoft;

  /// Gradien kartu utama, meniru kartu biru lembut pada referensi.
  static List<Color> heroGradient(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [Color(0xFF1C2B57), Color(0xFF273F7C)]
      : const [Color(0xFFD9E4FF), Color(0xFFF0F5FF)];

  /// Gradien tombol/batang biru yang lebih pekat.
  static const List<Color> blueGradient = [
    Color(0xFF5B86FF),
    Color(0xFF3D6BF5),
  ];
}

/// Penanda bahwa aplikasi memakai palet Material You dari wallpaper HP.
class SystemTint extends ThemeExtension<SystemTint> {
  const SystemTint({required this.enabled});

  final bool enabled;

  @override
  SystemTint copyWith({bool? enabled}) =>
      SystemTint(enabled: enabled ?? this.enabled);

  @override
  SystemTint lerp(covariant ThemeExtension<SystemTint>? other, double t) {
    if (other is! SystemTint) return this;
    return t < 0.5 ? this : other;
  }
}

class AppTheme {
  const AppTheme._();

  static const String _font = 'Poppins';

  /// Menandai bahwa palet Material You perangkat sedang dipakai. Widget yang
  /// sebelumnya memakai warna biru khas aplikasi bisa membacanya untuk
  /// memilih warna turunan dari [ColorScheme] sistem.
  static bool usesSystemTint(BuildContext context) =>
      Theme.of(context).extension<SystemTint>()?.enabled ?? false;

  static ThemeData light({ColorScheme? dynamicScheme}) => _build(
    dynamicScheme == null
        ? _lightScheme()
        : _dynamic(_lightScheme(), dynamicScheme),
    dynamicScheme?.surface ?? AppPalette.bone,
    isDynamic: dynamicScheme != null,
  );

  static ThemeData dark({ColorScheme? dynamicScheme}) => _build(
    dynamicScheme == null
        ? _darkScheme()
        : _dynamic(_darkScheme(), dynamicScheme),
    dynamicScheme?.surface ?? AppPalette.darkBackground,
    isDynamic: dynamicScheme != null,
  );

  /// Mengganti warna aksen dan permukaan bawaan aplikasi dengan palet
  /// Material You dari wallpaper perangkat (Android 12+).
  static ColorScheme _dynamic(ColorScheme base, ColorScheme system) =>
      base.copyWith(
        primary: system.primary,
        onPrimary: system.onPrimary,
        primaryContainer: system.primaryContainer,
        onPrimaryContainer: system.onPrimaryContainer,
        secondary: system.secondary,
        onSecondary: system.onSecondary,
        secondaryContainer: system.secondaryContainer,
        onSecondaryContainer: system.onSecondaryContainer,
        tertiary: system.tertiary,
        onTertiary: system.onTertiary,
        tertiaryContainer: system.tertiaryContainer,
        onTertiaryContainer: system.onTertiaryContainer,
        error: system.error,
        onError: system.onError,
        errorContainer: system.errorContainer,
        onErrorContainer: system.onErrorContainer,
        // Kartu memakai surfaceContainerLow agar tetap terlihat terpisah
        // dari latar yang memakai warna surface sistem.
        surface: system.surfaceContainerLow,
        onSurface: system.onSurface,
        onSurfaceVariant: system.onSurfaceVariant,
        surfaceContainerLowest: system.surfaceContainerLowest,
        surfaceContainerLow: system.surfaceContainerLow,
        surfaceContainer: system.surfaceContainer,
        surfaceContainerHigh: system.surfaceContainerHigh,
        surfaceContainerHighest: system.surfaceContainerHighest,
        outline: system.outline,
        outlineVariant: system.outlineVariant,
        inverseSurface: system.inverseSurface,
        onInverseSurface: system.onInverseSurface,
        inversePrimary: system.inversePrimary,
      );

  static ColorScheme _lightScheme() => const ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.blue,
    onPrimary: Colors.white,
    primaryContainer: AppPalette.blueSoft,
    onPrimaryContainer: AppPalette.blueInk,
    secondary: AppPalette.lilac,
    onSecondary: Colors.white,
    secondaryContainer: AppPalette.lilacSoft,
    onSecondaryContainer: AppPalette.lilacInk,
    tertiary: AppPalette.mint,
    onTertiary: Colors.white,
    tertiaryContainer: AppPalette.mintSoft,
    onTertiaryContainer: AppPalette.mintInk,
    error: AppPalette.danger,
    onError: Colors.white,
    errorContainer: AppPalette.dangerSoft,
    onErrorContainer: AppPalette.dangerInk,
    surface: AppPalette.card,
    onSurface: AppPalette.navy,
    onSurfaceVariant: AppPalette.navySoft,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFBFBFE),
    surfaceContainer: AppPalette.bone,
    surfaceContainerHigh: Color(0xFFF0F3FB),
    surfaceContainerHighest: AppPalette.boneDeep,
    outline: Color(0xFFC9D1E5),
    outlineVariant: AppPalette.line,
    shadow: Color(0x140F1729),
    scrim: Color(0x660F1729),
    inverseSurface: AppPalette.navy,
    onInverseSurface: AppPalette.bone,
    inversePrimary: Color(0xFFB9CCFF),
  );

  static ColorScheme _darkScheme() => const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7E9DFF),
    onPrimary: Color(0xFF0A1B4A),
    primaryContainer: AppPalette.darkBlueSoft,
    onPrimaryContainer: AppPalette.darkBlueInk,
    secondary: Color(0xFFB0A6FF),
    onSecondary: Color(0xFF231A5C),
    secondaryContainer: Color(0xFF2C2757),
    onSecondaryContainer: Color(0xFFE0DBFF),
    tertiary: Color(0xFF5ADFC4),
    onTertiary: Color(0xFF00382E),
    tertiaryContainer: Color(0xFF143D36),
    onTertiaryContainer: Color(0xFFB8F4E7),
    error: Color(0xFFFF8F92),
    onError: Color(0xFF4A0B0D),
    errorContainer: Color(0xFF4A2124),
    onErrorContainer: Color(0xFFFFDADB),
    surface: AppPalette.darkSurface,
    onSurface: AppPalette.darkInk,
    onSurfaceVariant: AppPalette.darkInkSoft,
    surfaceContainerLowest: Color(0xFF080C18),
    surfaceContainerLow: Color(0xFF101627),
    surfaceContainer: AppPalette.darkSurface,
    surfaceContainerHigh: AppPalette.darkSurfaceHigh,
    surfaceContainerHighest: Color(0xFF232D4A),
    outline: Color(0xFF46506E),
    outlineVariant: AppPalette.darkLine,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: AppPalette.darkInk,
    onInverseSurface: AppPalette.navy,
    inversePrimary: AppPalette.blue,
  );

  static ThemeData _build(
    ColorScheme scheme,
    Color background, {
    bool isDynamic = false,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final strong = isDynamic
        ? scheme.primary
        : (isDark ? AppPalette.blue : AppPalette.navy);
    final onStrong = isDynamic ? scheme.onPrimary : Colors.white;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      fontFamily: _font,
      extensions: <ThemeExtension<dynamic>>[SystemTint(enabled: isDynamic)],
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: _font,
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        )
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
            height: 1.08,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
            height: 1.16,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.2,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontFamily: _font,
            height: 1.5,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontFamily: _font,
            height: 1.5,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontFamily: _font,
            height: 1.45,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
          labelMedium: base.textTheme.labelMedium?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
          ),
          labelSmall: base.textTheme.labelSmall?.copyWith(
            fontFamily: _font,
            fontWeight: FontWeight.w600,
          ),
        );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return base.copyWith(
      textTheme: textTheme,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: scheme.onSurface),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1.5,
        shadowColor: const Color(0x1A0F1729),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: isDark
                ? scheme.outlineVariant
                : scheme.outlineVariant.withValues(alpha: 0.0),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerHigh.withValues(alpha: 0.7),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark
                ? Colors.transparent
                : scheme.outlineVariant.withValues(alpha: 0.9),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: strong,
          foregroundColor: onStrong,
          disabledBackgroundColor: strong.withValues(alpha: 0.4),
          disabledForegroundColor: onStrong.withValues(alpha: 0.8),
          minimumSize: const Size(0, 54),
          shape: buttonShape,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 54),
          shape: buttonShape,
          side: BorderSide(color: scheme.outlineVariant, width: 1.3),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: isDark ? scheme.surfaceContainerHigh : scheme.surface,
        selectedColor: scheme.primary,
        disabledColor: scheme.surfaceContainerHighest,
        side: BorderSide(
          color: isDark
              ? scheme.outlineVariant
              : scheme.outlineVariant.withValues(alpha: 0.9),
        ),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: isDark
                  ? scheme.outlineVariant
                  : scheme.outlineVariant.withValues(alpha: 0.9),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }
            return isDark ? scheme.surfaceContainerHigh : scheme.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return scheme.onSurfaceVariant;
          }),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontSize: 13),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: strong,
        foregroundColor: onStrong,
        elevation: 6,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDynamic
            ? scheme.inverseSurface
            : (isDark ? AppPalette.darkInk : AppPalette.navy),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDynamic
              ? scheme.onInverseSurface
              : (isDark ? AppPalette.navy : Colors.white),
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.7),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: isDark
            ? scheme.surfaceContainerHigh
            : AppPalette.boneDeep,
        circularTrackColor: isDark
            ? scheme.surfaceContainerHigh
            : AppPalette.boneDeep,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return scheme.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.onSurfaceVariant;
        }),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppPalette.darkInk : AppPalette.navy,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: textTheme.labelSmall?.copyWith(
          color: isDark ? AppPalette.navy : Colors.white,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.25),
        selectionHandleColor: scheme.primary,
      ),
    );
  }
}
