// The visual language of MyTrainer: chalk and rubber surfaces, colours taken
// from competition weight plates, and condensed numerals for quick reading.
import 'package:flutter/material.dart';

/// Font families in one place, so they can be swapped together.
const bodyFont = 'SofiaSans';
const numberFont = 'SofiaSansExtraCondensed';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.sunken,
    required this.ink,
    required this.muted,
    required this.line,
    required this.rubber,
    required this.onRubber,
    required this.plate,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.water,
    required this.band,
    required this.error,
  });

  final Color bg;
  final Color surface;

  /// Input fields and tracks, one step below [surface].
  final Color sunken;
  final Color ink;
  final Color muted;
  final Color line;

  /// Navigation bar.
  final Color rubber;
  final Color onRubber;

  /// The red 25 kg plate: the camera button and the pointer on scales.
  final Color plate;

  // Data colours, checked for colour-blind separation. Always shown with a label.
  final Color protein;
  final Color carbs;
  final Color fat;
  final Color water;

  /// The ±10 % target zone on a scale.
  final Color band;
  final Color error;

  /// The background of the logo, the same in both themes. Also res/values/colors.xml.
  static const night = Color(0xFF00031C);

  static const light = AppColors(
    bg: Color(0xFFECEEF0),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFE7EAEE),
    ink: Color(0xFF16181C),
    muted: Color(0xFF565D67),
    line: Color(0xFFD3D8DE),
    rubber: Color(0xFF1B1D22),
    onRubber: Color(0xFFF4F5F6),
    plate: Color(0xFFC8202F),
    protein: Color(0xFF1F57C3),
    carbs: Color(0xFFD08A00),
    fat: Color(0xFF1E8A5A),
    water: Color(0xFF0E7C9B),
    band: Color(0xFFC2CAD3),
    error: Color(0xFFB3141F),
  );

  static const dark = AppColors(
    bg: Color(0xFF121417),
    surface: Color(0xFF1D2025),
    sunken: Color(0xFF282C33),
    ink: Color(0xFFF1F3F5),
    muted: Color(0xFFA6AEB8),
    line: Color(0xFF343A42),
    rubber: Color(0xFF24272D),
    onRubber: Color(0xFFF4F5F6),
    plate: Color(0xFFD42B3A),
    protein: Color(0xFF4F86EE),
    carbs: Color(0xFFC99210),
    fat: Color(0xFF35A06B),
    water: Color(0xFF35A0C0),
    band: Color(0xFF4A535E),
    error: Color(0xFFFF8A8F),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}

/// Numerals: condensed, all digits equally wide so values don't jump.
TextStyle numberStyle(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
    TextStyle(
      fontFamily: numberFont,
      fontSize: size,
      height: 1.05,
      letterSpacing: -0.02 * size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

ThemeData appTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.ink,
    onPrimary: c.surface,
    primaryContainer: c.sunken,
    onPrimaryContainer: c.ink,
    secondary: c.ink,
    onSecondary: c.surface,
    secondaryContainer: c.ink,
    onSecondaryContainer: c.surface,
    tertiary: c.plate,
    onTertiary: Colors.white,
    error: c.error,
    onError: c.surface,
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surface,
    surfaceContainerHighest: c.sunken,
    outline: c.muted,
    outlineVariant: c.line,
    inverseSurface: c.rubber,
    onInverseSurface: c.onRubber,
  );
  const radius = BorderRadius.all(Radius.circular(10));
  TextStyle t(double size, FontWeight w, {double height = 1.35, Color? color}) => TextStyle(
      fontFamily: bodyFont,
      fontSize: size,
      fontWeight: w,
      height: height,
      letterSpacing: 0,
      color: color ?? c.ink);
  final text = TextTheme(
    headlineMedium: t(28, FontWeight.w700, height: 1.15),
    headlineSmall: t(23, FontWeight.w700, height: 1.2),
    titleLarge: t(20, FontWeight.w700, height: 1.25),
    titleMedium: t(16, FontWeight.w700),
    titleSmall: t(14, FontWeight.w700),
    bodyLarge: t(16, FontWeight.w400),
    bodyMedium: t(14, FontWeight.w400),
    bodySmall: t(13, FontWeight.w400, color: c.muted),
    labelLarge: t(15, FontWeight.w700),
    labelMedium: t(13, FontWeight.w500),
    labelSmall: t(12, FontWeight.w500),
  );
  OutlineInputBorder border(Color color, [double w = 1]) =>
      OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: color, width: w));
  const buttonShape = RoundedRectangleBorder(borderRadius: radius);
  const buttonSize = Size(48, 50);

  return ThemeData(
    colorScheme: scheme,
    extensions: [c],
    fontFamily: bodyFont,
    textTheme: text,
    scaffoldBackgroundColor: c.bg,
    splashFactory: InkRipple.splashFactory,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      border: border(c.line),
      enabledBorder: border(c.line),
      focusedBorder: border(c.ink, 2),
      errorBorder: border(c.error),
      focusedErrorBorder: border(c.error, 2),
      labelStyle: TextStyle(color: c.muted),
      hintStyle: TextStyle(color: c.muted),
      errorMaxLines: 4,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: buttonSize, shape: buttonShape, textStyle: text.labelLarge)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: buttonSize,
            shape: buttonShape,
            foregroundColor: c.ink,
            side: BorderSide(color: c.line),
            textStyle: text.labelLarge)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            shape: buttonShape,
            foregroundColor: c.ink,
            textStyle: text.labelLarge)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: const WidgetStatePropertyAll(buttonShape),
        side: WidgetStatePropertyAll(BorderSide(color: c.line)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.ink : c.surface),
        foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.surface : c.ink),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.ink,
      side: BorderSide(color: c.line),
      shape: buttonShape,
      labelStyle: text.labelMedium,
      secondaryLabelStyle: text.labelMedium!.copyWith(color: c.surface),
      showCheckmark: false,
    ),
    listTileTheme: ListTileThemeData(iconColor: c.muted, textColor: c.ink),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.line,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.rubber,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.onRubber),
      shape: buttonShape,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.ink),
  );
}
