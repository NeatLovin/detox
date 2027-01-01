import 'package:flutter/material.dart';

/// Colors with a meaning. Everything else is ink on a neutral ground, so a
/// color on screen always stands for a piece of data.
@immutable
class DetoxColors extends ThemeExtension<DetoxColors> {
  const DetoxColors({
    required this.ground,
    required this.sheet,
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.line,
    required this.day,
    required this.hollow,
    required this.sport,
    required this.onSport,
    required this.relapse,
    required this.relapseSoft,
    required this.goal,
  });

  static const light = DetoxColors(
    ground: Color(0xFFF5F7FA),
    sheet: Color(0xFFFFFFFF),
    ink: Color(0xFF152238),
    onInk: Color(0xFFFFFFFF),
    muted: Color(0xFF5A6780),
    line: Color(0xFFDDE3EC),
    day: Color(0xFFE1E7F0),
    hollow: Color(0xFFCBD3E0),
    sport: Color(0xFF2447D6),
    onSport: Color(0xFFFFFFFF),
    relapse: Color(0xFFE8930C),
    relapseSoft: Color(0xFFF4D5A3),
    goal: Color(0xFF7C89A1),
  );

  static const dark = DetoxColors(
    ground: Color(0xFF111722),
    sheet: Color(0xFF1A2231),
    ink: Color(0xFFEEF2F8),
    onInk: Color(0xFF111722),
    muted: Color(0xFFA3AFC4),
    line: Color(0xFF283245),
    day: Color(0xFF232D3F),
    hollow: Color(0xFF3A465C),
    sport: Color(0xFF5C7CFF),
    onSport: Color(0xFF0B1020),
    relapse: Color(0xFFFFB445),
    relapseSoft: Color(0xFF6B4F26),
    goal: Color(0xFF7F8DA8),
  );

  final Color ground;
  final Color sheet;
  final Color ink;
  final Color onInk;
  final Color muted;
  final Color line;

  /// A tracked day with nothing to report.
  final Color day;

  /// Outline of a day not filled in.
  final Color hollow;
  final Color sport;
  final Color onSport;
  final Color relapse;
  final Color relapseSoft;

  /// A habit reached, other than sport.
  final Color goal;

  @override
  DetoxColors copyWith() => this;

  @override
  DetoxColors lerp(DetoxColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return DetoxColors(
      ground: mix(ground, other.ground),
      sheet: mix(sheet, other.sheet),
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      day: mix(day, other.day),
      hollow: mix(hollow, other.hollow),
      sport: mix(sport, other.sport),
      onSport: mix(onSport, other.onSport),
      relapse: mix(relapse, other.relapse),
      relapseSoft: mix(relapseSoft, other.relapseSoft),
      goal: mix(goal, other.goal),
    );
  }
}

extension DetoxColorsContext on BuildContext {
  DetoxColors get colors => Theme.of(this).extension<DetoxColors>()!;
}

abstract final class AppTheme {
  static const fontFamily = 'HankenGrotesk';

  /// Side margin of every screen.
  static const gutter = 20.0;

  static ThemeData light() => _build(DetoxColors.light, Brightness.light);
  static ThemeData dark() => _build(DetoxColors.dark, Brightness.dark);

  static ThemeData _build(DetoxColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.ink,
      onPrimary: c.onInk,
      primaryContainer: c.day,
      onPrimaryContainer: c.ink,
      secondary: c.ink,
      onSecondary: c.onInk,
      secondaryContainer: c.day,
      onSecondaryContainer: c.ink,
      tertiary: c.sport,
      onTertiary: c.onSport,
      error: brightness == Brightness.light
          ? const Color(0xFFB3261E)
          : const Color(0xFFFF9C94),
      onError: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF3B0906),
      surface: c.ground,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.ground,
      surfaceContainerLow: c.sheet,
      surfaceContainer: c.sheet,
      surfaceContainerHigh: c.sheet,
      surfaceContainerHighest: c.day,
      outline: c.hollow,
      outlineVariant: c.line,
    );
    const tabular = [FontFeature.tabularFigures()];
    TextStyle style(double size, double height, FontWeight weight, {double spacing = 0}) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          letterSpacing: spacing,
          color: c.ink,
          fontFeatures: tabular,
        );
    final text = TextTheme(
      // The one big number of a screen.
      displayLarge: style(54, 58, FontWeight.w700, spacing: -1.9),
      displayMedium: style(44, 50, FontWeight.w700, spacing: -1.5),
      displaySmall: style(48, 52, FontWeight.w700, spacing: -1.9),
      headlineLarge: style(28, 34, FontWeight.w700, spacing: -0.5),
      headlineMedium: style(26, 32, FontWeight.w700, spacing: -0.5),
      headlineSmall: style(24, 30, FontWeight.w700, spacing: -0.5),
      titleLarge: style(20, 26, FontWeight.w600, spacing: -0.2),
      titleMedium: style(17, 23, FontWeight.w600),
      titleSmall: style(16, 22, FontWeight.w500),
      bodyLarge: style(17, 24, FontWeight.w500),
      bodyMedium: style(16, 23, FontWeight.w400),
      bodySmall: style(14, 19, FontWeight.w400).copyWith(color: c.muted),
      labelLarge: style(16, 20, FontWeight.w600),
      labelMedium: style(15, 20, FontWeight.w500),
      labelSmall: style(13, 16, FontWeight.w500),
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    OutlineInputBorder border(Color color, [double width = 1.5]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: scheme,
      textTheme: text,
      primaryTextTheme: text,
      scaffoldBackgroundColor: c.ground,
      splashFactory: InkSparkle.splashFactory,
      extensions: [c],
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(Icons.chevron_left, size: 28),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.ground,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        foregroundColor: c.ink,
        titleTextStyle: text.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: text.bodyMedium!.copyWith(color: c.muted),
        hintStyle: text.bodyMedium!.copyWith(color: c.muted),
        helperStyle: text.bodySmall,
        helperMaxLines: 3,
        errorMaxLines: 3,
        border: border(c.hollow),
        enabledBorder: border(c.hollow),
        disabledBorder: border(c.line),
        focusedBorder: border(c.ink, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: buttonShape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: c.ink,
          side: BorderSide(color: c.ink, width: 1.5),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          textStyle: text.labelLarge,
          minimumSize: const Size(48, 44),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(c.ground),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? c.hollow
              : states.contains(WidgetState.selected)
              ? c.ink
              : c.goal,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.sheet,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: const Color(0x80152238),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.sheet,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: text.labelMedium!.copyWith(color: c.onInk),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.ink, linearTrackColor: c.day),
    );
  }
}
