import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Spacing scale. Use these values only.
abstract final class Gap {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double page = 20; // left and right margin on every screen
  static const double xl = 24;
}

/// Smallest comfortable touch target.
const double kTouchTarget = 48;

/// Shadow of the bars that lie over the content.
const double kFloatingElevation = 3;

abstract final class Corner {
  static const double control = 10; // buttons, chips, fields
  static const double group = 12; // grouped lists and cards
  static const double sheet = 20; // bottom sheets and floating bars
}

/// Brand colors that ColorScheme has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.muted,
    required this.hairline,
    required this.controlBorder,
    required this.gold,
    required this.selectedRow,
    required this.brandCard,
    required this.onBrandCardMuted,
    required this.goldOnBrandCard,
    required this.tonal,
  });

  final Color muted;
  final Color hairline;
  final Color controlBorder;
  final Color gold;
  final Color selectedRow;
  final Color brandCard;
  final Color onBrandCardMuted;
  final Color goldOnBrandCard;

  /// Fill of the small buttons. Translucent, so it shows on every background.
  final Color tonal;

  /// The Kaaba is black in both themes. Always draw it with a gold outline.
  static const Color kaaba = Color(0xFF111111);

  static const light = AppColors(
    muted: Color(0xFF5F5B4E),
    hairline: Color(0xFFDDD5C4),
    controlBorder: Color(0xFF878070),
    gold: Color(0xFF7A5C16),
    selectedRow: Color(0xFFE3E8DE),
    brandCard: Color(0xFF1F5A46),
    onBrandCardMuted: Color(0xFFC5DAD1),
    goldOnBrandCard: Color(0xFFE9C877),
    tonal: Color(0x1A1F5A46),
  );

  static const dark = AppColors(
    muted: Color(0xFFABA899),
    hairline: Color(0xFF30362F),
    controlBorder: Color(0xFF858A80),
    gold: Color(0xFFD9B668),
    selectedRow: Color(0xFF24352D),
    brandCard: Color(0xFF1B4636),
    onBrandCardMuted: Color(0xFFB9D3C8),
    goldOnBrandCard: Color(0xFFE9C877),
    tonal: Color(0x248CC7AE),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? muted,
    Color? hairline,
    Color? controlBorder,
    Color? gold,
    Color? selectedRow,
    Color? brandCard,
    Color? onBrandCardMuted,
    Color? goldOnBrandCard,
    Color? tonal,
  }) {
    return AppColors(
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      controlBorder: controlBorder ?? this.controlBorder,
      gold: gold ?? this.gold,
      selectedRow: selectedRow ?? this.selectedRow,
      brandCard: brandCard ?? this.brandCard,
      onBrandCardMuted: onBrandCardMuted ?? this.onBrandCardMuted,
      goldOnBrandCard: goldOnBrandCard ?? this.goldOnBrandCard,
      tonal: tonal ?? this.tonal,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      muted: mix(muted, other.muted),
      hairline: mix(hairline, other.hairline),
      controlBorder: mix(controlBorder, other.controlBorder),
      gold: mix(gold, other.gold),
      selectedRow: mix(selectedRow, other.selectedRow),
      brandCard: mix(brandCard, other.brandCard),
      onBrandCardMuted: mix(onBrandCardMuted, other.onBrandCardMuted),
      goldOnBrandCard: mix(goldOnBrandCard, other.goldOnBrandCard),
      tonal: mix(tonal, other.tonal),
    );
  }
}

abstract final class AppTheme {
  // Must match the family name in pubspec.yaml.
  static const String displayFont = 'Amiri';
  static const uiFont = 'Roboto';

  /// Nastaliq face for Urdu translations.
  static const String urduFont = 'NotoNastaliq';

  static ThemeData get light => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1F5A46),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF7A5C16),
      onSecondary: Color(0xFFFFFFFF),
      error: Color(0xFFA32A20),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFFFBF8F0),
      onSurface: Color(0xFF1D1B16),
    ),
    AppColors.light,
    const Color(0xFFF5F1E6),
  );

  static ThemeData get dark => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8CC7AE),
      onPrimary: Color(0xFF0C2A1F),
      secondary: Color(0xFFD9B668),
      onSecondary: Color(0xFF2A1F05),
      error: Color(0xFFF2B0A8),
      onError: Color(0xFF4A0F09),
      surface: Color(0xFF1B201C),
      onSurface: Color(0xFFECE8DC),
    ),
    AppColors.dark,
    const Color(0xFF131714),
  );

  /// Status and navigation bar icons that are readable on the page color.
  /// The tab screens have no AppBar that would set them.
  static SystemUiOverlayStyle systemBars(Brightness brightness) =>
      (brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent);

  static ThemeData _build(ColorScheme scheme, AppColors c, Color page) {
    final ink = scheme.onSurface;
    TextStyle text(
      double size,
      double lineHeight,
      FontWeight weight, {
      Color? color,
      String? family,
    }) {
      return TextStyle(
        fontFamily: family ?? uiFont,
        // Arabic and Urdu names inside English UI text.
        fontFamilyFallback: const [displayFont],
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        letterSpacing: 0,
        color: color ?? ink,
      );
    }

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.control),
    );
    final buttonText = text(15, 20, FontWeight.w600);
    // Keeps a label of two lines away from the border.
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: Gap.lg,
      vertical: Gap.sm,
    );
    OutlineInputBorder field(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Corner.control),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      extensions: [c],
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        // One large number per screen, such as the Qibla angle.
        displayMedium: text(56, 60, FontWeight.w500),
        // Tab screen titles.
        headlineMedium: text(28, 36, FontWeight.w700, family: displayFont),
        // Pushed screen and sheet titles.
        titleLarge: text(22, 30, FontWeight.w700, family: displayFont),
        // Section titles.
        titleSmall: text(15, 20, FontWeight.w600),
        // Row titles and body.
        bodyLarge: text(16, 22, FontWeight.w400),
        // Row subtitles.
        bodyMedium: text(14, 20, FontWeight.w400, color: c.muted),
        // Smallest allowed text.
        bodySmall: text(13, 18, FontWeight.w400, color: c.muted),
      ),
      dividerTheme: DividerThemeData(color: c.hairline, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // Every screen with an app bar has a back button in front of the title.
        titleSpacing: 0,
        titleTextStyle: text(22, 30, FontWeight.w700, family: displayFont),
      ),
      navigationBarTheme: NavigationBarThemeData(
        // The floating bar behind it has the color.
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        height: 68,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? scheme.primary : c.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((s) {
          final on = s.contains(WidgetState.selected);
          return text(
            12,
            16,
            on ? FontWeight.w600 : FontWeight.w400,
            color: on ? scheme.primary : c.muted,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, kTouchTarget),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, kTouchTarget),
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: c.controlBorder),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(kTouchTarget, kTouchTarget),
          shape: buttonShape,
          textStyle: buttonText.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.surface,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.primary
              : c.controlBorder,
        ),
        // An icon keeps the thumb at one size; the check shows "on" without
        // relying on color.
        thumbIcon: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Icon(Icons.check, color: scheme.primary)
              : const Icon(Icons.check, color: Colors.transparent),
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? scheme.primary
              : c.controlBorder,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: c.hairline,
        thumbColor: scheme.primary,
        trackHeight: 4,
        // Lines the track up with the labels above it, at a 48dp touch height.
        padding: const EdgeInsets.symmetric(vertical: 14),
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.controlBorder,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Corner.sheet),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: text(16, 22, FontWeight.w400, color: c.muted),
        labelStyle: text(16, 22, FontWeight.w400, color: c.muted),
        suffixStyle: text(14, 20, FontWeight.w400, color: c.muted),
        errorMaxLines: 2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        enabledBorder: field(c.controlBorder, 1),
        focusedBorder: field(scheme.primary, 2),
        errorBorder: field(scheme.error, 1),
        focusedErrorBorder: field(scheme.error, 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        showCheckmark: false,
        side: WidgetStateBorderSide.resolveWith(
          (s) => BorderSide(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : c.controlBorder,
          ),
        ),
        shape: buttonShape,
        labelStyle: text(14, 20, FontWeight.w500).copyWith(
          color: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : ink,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.sheet),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: buttonShape,
      ),
    );
  }
}
