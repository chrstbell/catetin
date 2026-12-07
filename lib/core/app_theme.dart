import 'package:flutter/material.dart';

/// Palet hangat ala buku catatan: krem, koral, dan warna pastel ceria.
class AppPalette {
  const AppPalette._();

  static const Color coral = Color(0xFFF26457);
  static const Color coralDark = Color(0xFFD94C40);
  static const Color coralSoft = Color(0xFFFFE4DE);
  static const Color cream = Color(0xFFFAF2E5);
  static const Color creamDeep = Color(0xFFF3E5D3);
  static const Color ink = Color(0xFF241E1A);
  static const Color inkSoft = Color(0xFF7D7167);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFEEDFCD);

  static const Color mint = Color(0xFF58C3A2);
  static const Color mintSoft = Color(0xFFDDF4EA);
  static const Color mintInk = Color(0xFF1D6B55);
  static const Color lemon = Color(0xFFF6C445);
  static const Color lemonSoft = Color(0xFFFDF0C7);
  static const Color lemonInk = Color(0xFF7A5A00);
  static const Color sky = Color(0xFF6FA8F5);
  static const Color skySoft = Color(0xFFE1EEFC);
  static const Color lilac = Color(0xFF9B8CF6);
  static const Color lilacSoft = Color(0xFFE9E3FD);
  static const Color pink = Color(0xFFF29BB6);
  static const Color pinkSoft = Color(0xFFFBE2E9);
  static const Color green = Color(0xFF3E9B6B);
  static const Color greenSoft = Color(0xFFDFF3E7);
  static const Color danger = Color(0xFFD9534F);
  static const Color dangerSoft = Color(0xFFFBE1DD);

  // Latar gelap yang tetap hangat, bukan hitam pekat.
  static const Color darkBackground = Color(0xFF17120F);
  static const Color darkSurface = Color(0xFF221B16);
  static const Color darkSurfaceHigh = Color(0xFF2D241E);
  static const Color darkLine = Color(0xFF3A2F27);
  static const Color darkInk = Color(0xFFFBF1E6);
  static const Color darkInkSoft = Color(0xFFBCAC9D);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(_lightScheme(), AppPalette.cream);

  static ThemeData dark() =>
      _build(_darkScheme(), AppPalette.darkBackground);

  static ColorScheme _lightScheme() => const ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.coral,
    onPrimary: Colors.white,
    primaryContainer: AppPalette.coralSoft,
    onPrimaryContainer: AppPalette.coralDark,
    secondary: AppPalette.mint,
    onSecondary: Colors.white,
    secondaryContainer: AppPalette.mintSoft,
    onSecondaryContainer: AppPalette.mintInk,
    tertiary: AppPalette.lemon,
    onTertiary: AppPalette.ink,
    tertiaryContainer: AppPalette.lemonSoft,
    onTertiaryContainer: AppPalette.lemonInk,
    error: AppPalette.danger,
    onError: Colors.white,
    errorContainer: AppPalette.dangerSoft,
    onErrorContainer: Color(0xFF8A2B22),
    surface: AppPalette.card,
    onSurface: AppPalette.ink,
    onSurfaceVariant: AppPalette.inkSoft,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFFF9F0),
    surfaceContainer: AppPalette.cream,
    surfaceContainerHigh: Color(0xFFF7ECDD),
    surfaceContainerHighest: AppPalette.creamDeep,
    outline: Color(0xFFD9C7B2),
    outlineVariant: AppPalette.line,
    shadow: Color(0x1A4A2E1E),
    scrim: Color(0x66241E1A),
    inverseSurface: AppPalette.ink,
    onInverseSurface: AppPalette.cream,
    inversePrimary: Color(0xFFFFB4A8),
  );

  static ColorScheme _darkScheme() => const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF8A7C),
    onPrimary: Color(0xFF4A110C),
    primaryContainer: Color(0xFF4A211C),
    onPrimaryContainer: Color(0xFFFFDAD3),
    secondary: Color(0xFF7FD8BC),
    onSecondary: Color(0xFF06382B),
    secondaryContainer: Color(0xFF1E3F35),
    onSecondaryContainer: Color(0xFFBCEBD9),
    tertiary: Color(0xFFF6C445),
    onTertiary: Color(0xFF3E2E00),
    tertiaryContainer: Color(0xFF4A3A0B),
    onTertiaryContainer: Color(0xFFFFE9A8),
    error: Color(0xFFFF8B84),
    onError: Color(0xFF5A0F0B),
    errorContainer: Color(0xFF4A211E),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppPalette.darkSurface,
    onSurface: AppPalette.darkInk,
    onSurfaceVariant: AppPalette.darkInkSoft,
    surfaceContainerLowest: Color(0xFF120E0B),
    surfaceContainerLow: Color(0xFF1C1612),
    surfaceContainer: AppPalette.darkSurface,
    surfaceContainerHigh: AppPalette.darkSurfaceHigh,
    surfaceContainerHighest: Color(0xFF372C25),
    outline: Color(0xFF5A4A3E),
    outlineVariant: AppPalette.darkLine,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: AppPalette.darkInk,
    onInverseSurface: AppPalette.ink,
    inversePrimary: AppPalette.coral,
  );

  static ThemeData _build(ColorScheme scheme, Color background) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      fontFamily: 'Nunito',
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: 'Nunito',
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        )
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            letterSpacing: -1.4,
            height: 1.05,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.12,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            height: 1.15,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(
            fontFamily: 'Nunito',
            height: 1.45,
          ),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(
            fontFamily: 'Nunito',
            height: 1.4,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            fontFamily: 'Nunito',
            height: 1.35,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
          labelMedium: base.textTheme.labelMedium?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
          labelSmall: base.textTheme.labelSmall?.copyWith(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
          ),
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
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(
          alpha: scheme.brightness == Brightness.light ? 0.58 : 0.5,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withValues(alpha: 0.4),
          disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.8),
          minimumSize: const Size(0, 56),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 56),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outlineVariant, width: 1.4),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          shape: const StadiumBorder(),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        disabledColor: scheme.surfaceContainerHighest,
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w800,
        ),
        checkmarkColor: scheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return scheme.primary;
            return scheme.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimary;
            }
            return scheme.onSurfaceVariant;
          }),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontSize: 14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        highlightElevation: 3,
        shape: const StadiumBorder(),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.brightness == Brightness.light
            ? AppPalette.ink
            : AppPalette.darkInk,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.brightness == Brightness.light
              ? AppPalette.cream
              : AppPalette.ink,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.titleLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return scheme.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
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
          color: scheme.brightness == Brightness.light
              ? AppPalette.ink
              : AppPalette.darkInk,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: textTheme.labelSmall?.copyWith(
          color: scheme.brightness == Brightness.light
              ? AppPalette.cream
              : AppPalette.ink,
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
