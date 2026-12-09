import 'package:flutter/material.dart';

/// Centralised, theme-aware palette.
///
/// Exposed through [ThemeData.extensions] so widgets read it via
/// `context.colors`, which makes them rebuild automatically whenever the
/// active light/dark [ThemeData] changes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.accent,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.error,
    required this.onError,
    required this.royalBlue,
    required this.electricBlue,
    required this.skyBlue,
    required this.lightCyan,
    required this.deepNavy,
    required this.pureWhite,
    required this.lightBg,
    required this.waveLayer1,
    required this.waveLayer2,
    required this.waveLayer3,
    required this.waveLayer4,
    required this.waveLayer5,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color accent;

  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;

  final Color onSurface;
  final Color onSurfaceVariant;

  final Color outline;
  final Color outlineVariant;

  final Color error;
  final Color onError;

  // Brand / decorative colours (identical across modes).
  final Color royalBlue;
  final Color electricBlue;
  final Color skyBlue;
  final Color lightCyan;
  final Color deepNavy;
  final Color pureWhite;
  final Color lightBg;

  // Splash 5-layer wave colours & opacities.
  final Color waveLayer1;
  final Color waveLayer2;
  final Color waveLayer3;
  final Color waveLayer4;
  final Color waveLayer5;

  static const AppPalette light = AppPalette(
    primary: Color(0xFF0755D8),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEEF0FF),
    onPrimaryContainer: Color(0xFF061D63),
    secondary: Color(0xFF0877F2),
    onSecondary: Color(0xFF0F0F0F),
    secondaryContainer: Color(0xFFE2F3FF),
    onSecondaryContainer: Color(0xFF061D63),
    accent: Color(0xFF36A9F4),
    surface: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F9FC),
    surfaceContainer: Color(0xFFEFF1F4),
    surfaceContainerHigh: Color(0xFFE0E3E6),
    onSurface: Color(0xFF061D63),
    onSurfaceVariant: Color(0xFF434654),
    outline: Color(0xFF8D90A0),
    outlineVariant: Color(0xFFDFE2F3),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    royalBlue: Color(0xFF0755D8),
    electricBlue: Color(0xFF0877F2),
    skyBlue: Color(0xFF55BCEB),
    lightCyan: Color(0xFF36A9F4),
    deepNavy: Color(0xFF061D63),
    pureWhite: Color(0xFFFFFFFF),
    lightBg: Color(0xFFF7F9FC),
    waveLayer1: Color(0x6655BCEB),
    waveLayer2: Color(0x9936A9F4),
    waveLayer3: Color(0xD90877F2),
    waveLayer4: Color(0xFF0755D8),
    waveLayer5: Color(0xFF061D63),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFF246BFD),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF152A52),
    onPrimaryContainer: Color(0xFFDCE6FF),
    secondary: Color(0xFF35C9E8),
    onSecondary: Color(0xFF06121F),
    secondaryContainer: Color(0xFF123141),
    onSecondaryContainer: Color(0xFFCFEFF7),
    accent: Color(0xFF35C9E8),
    surface: Color(0xFF0B1220),
    surfaceContainerLow: Color(0xFF151F32),
    surfaceContainer: Color(0xFF1A2740),
    surfaceContainerHigh: Color(0xFF1F2E49),
    onSurface: Color(0xFFF4F7FC),
    onSurfaceVariant: Color(0xFFA6B2C5),
    outline: Color(0xFF3B4A63),
    outlineVariant: Color(0xFF26344B),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    royalBlue: Color(0xFF0755D8),
    electricBlue: Color(0xFF0877F2),
    skyBlue: Color(0xFF55BCEB),
    lightCyan: Color(0xFF36A9F4),
    deepNavy: Color(0xFF061D63),
    pureWhite: Color(0xFFFFFFFF),
    lightBg: Color(0xFFF7F9FC),
    waveLayer1: Color(0x6655BCEB),
    waveLayer2: Color(0x9936A9F4),
    waveLayer3: Color(0xD90877F2),
    waveLayer4: Color(0xFF0755D8),
    waveLayer5: Color(0xFF061D63),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? accent,
    Color? surface,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? error,
    Color? onError,
    Color? royalBlue,
    Color? electricBlue,
    Color? skyBlue,
    Color? lightCyan,
    Color? deepNavy,
    Color? pureWhite,
    Color? lightBg,
    Color? waveLayer1,
    Color? waveLayer2,
    Color? waveLayer3,
    Color? waveLayer4,
    Color? waveLayer5,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      accent: accent ?? this.accent,
      surface: surface ?? this.surface,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      royalBlue: royalBlue ?? this.royalBlue,
      electricBlue: electricBlue ?? this.electricBlue,
      skyBlue: skyBlue ?? this.skyBlue,
      lightCyan: lightCyan ?? this.lightCyan,
      deepNavy: deepNavy ?? this.deepNavy,
      pureWhite: pureWhite ?? this.pureWhite,
      lightBg: lightBg ?? this.lightBg,
      waveLayer1: waveLayer1 ?? this.waveLayer1,
      waveLayer2: waveLayer2 ?? this.waveLayer2,
      waveLayer3: waveLayer3 ?? this.waveLayer3,
      waveLayer4: waveLayer4 ?? this.waveLayer4,
      waveLayer5: waveLayer5 ?? this.waveLayer5,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      onPrimaryContainer: Color.lerp(
        onPrimaryContainer,
        other.onPrimaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryContainer: Color.lerp(
        secondaryContainer,
        other.secondaryContainer,
        t,
      )!,
      onSecondaryContainer: Color.lerp(
        onSecondaryContainer,
        other.onSecondaryContainer,
        t,
      )!,
      accent: Color.lerp(accent, other.accent, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainerLow: Color.lerp(
        surfaceContainerLow,
        other.surfaceContainerLow,
        t,
      )!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceContainerHigh: Color.lerp(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
        t,
      )!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      royalBlue: Color.lerp(royalBlue, other.royalBlue, t)!,
      electricBlue: Color.lerp(electricBlue, other.electricBlue, t)!,
      skyBlue: Color.lerp(skyBlue, other.skyBlue, t)!,
      lightCyan: Color.lerp(lightCyan, other.lightCyan, t)!,
      deepNavy: Color.lerp(deepNavy, other.deepNavy, t)!,
      pureWhite: Color.lerp(pureWhite, other.pureWhite, t)!,
      lightBg: Color.lerp(lightBg, other.lightBg, t)!,
      waveLayer1: Color.lerp(waveLayer1, other.waveLayer1, t)!,
      waveLayer2: Color.lerp(waveLayer2, other.waveLayer2, t)!,
      waveLayer3: Color.lerp(waveLayer3, other.waveLayer3, t)!,
      waveLayer4: Color.lerp(waveLayer4, other.waveLayer4, t)!,
      waveLayer5: Color.lerp(waveLayer5, other.waveLayer5, t)!,
    );
  }
}

/// Convenience accessor so widgets can read the active palette with
/// `context.colors`, establishing the theme dependency that drives rebuilds.
extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
