import 'package:flutter/material.dart';

/// Kept for older call sites; prefer [Pal] via `context.pal`.
class Brand {
  static const emerald = Color(0xFF1F5A47);
  static const emeraldDark = Color(0xFF163F32);
  static const gold = Color(0xFFA9822B);
}

const kArabicFont = 'AmiriQuran';
const kUrduFont = 'NotoNastaliq';
const kSerif = 'Amiri';

/// The app's palette: warm paper, ink, one green accent and a gold used only for hairlines/ornaments.
class Pal {
  const Pal({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.gold,
    required this.dark,
  });

  final Color bg, surface, ink, muted, line, accent, gold;
  final bool dark;

  static const light = Pal(
    bg: Color(0xFFF6F1E6),
    surface: Color(0xFFFBF8F1),
    ink: Color(0xFF1E1C17),
    muted: Color(0xFF706A5C),
    line: Color(0xFFDDD5C2),
    accent: Color(0xFF1F5A47),
    gold: Color(0xFFA9822B),
    dark: false,
  );
  static const night = Pal(
    bg: Color(0xFF101311),
    surface: Color(0xFF171B18),
    ink: Color(0xFFECE6D6),
    muted: Color(0xFF9A9584),
    line: Color(0xFF2B312C),
    accent: Color(0xFF74C3A3),
    gold: Color(0xFFD1AC55),
    dark: true,
  );
}

extension PalX on BuildContext {
  Pal get pal =>
      Theme.of(this).brightness == Brightness.dark ? Pal.night : Pal.light;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.night : Pal.light;
  final scheme = ColorScheme.fromSeed(seedColor: Brand.emerald, brightness: b)
      .copyWith(
        primary: p.accent,
        onPrimary: p.dark ? const Color(0xFF0B1511) : Colors.white,
        secondary: p.gold,
        surface: p.bg,
        onSurface: p.ink,
        outlineVariant: p.line,
        surfaceContainerHighest: p.surface,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kSerif,
        color: p.ink,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: p.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.accent.withValues(alpha: p.dark ? 0.2 : 0.12),
      indicatorShape: const StadiumBorder(),
      height: 68,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? p.accent : p.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11.5,
          letterSpacing: 0.3,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? p.accent : p.muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
      hintStyle: TextStyle(color: p.muted),
      border: UnderlineInputBorder(borderSide: BorderSide(color: p.line)),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: p.accent, width: 1.6),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: p.accent,
      side: BorderSide(color: p.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: TextStyle(color: p.ink, fontSize: 13),
      secondaryLabelStyle: TextStyle(color: scheme.onPrimary, fontSize: 13),
      checkmarkColor: scheme.onPrimary,
      showCheckmark: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 24),
    ),
    dividerTheme: DividerThemeData(color: p.line, space: 1, thickness: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accent,
      thumbColor: p.accent,
      inactiveTrackColor: p.line,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}

/// Eastern Arabic-Indic digits for ayah numbers.
String arabicDigits(int n) {
  const d = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

String two(int n) => n.toString().padLeft(2, '0');

/// 12-hour clock, e.g. "5:03 AM".
String fmtTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  // LRM keeps "12:34 PM" in reading order inside right-to-left (Urdu) text.
  return '\u200E$h:${two(t.minute)} ${t.hour < 12 ? 'AM' : 'PM'}';
}
