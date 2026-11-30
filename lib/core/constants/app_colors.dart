import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Palette
  static const Color royalBlue = Color(0xFF0755D8);
  static const Color electricBlue = Color(0xFF0877F2);
  static const Color skyBlue = Color(0xFF55BCEB);
  static const Color lightCyan = Color(0xFF36A9F4);
  static const Color deepNavy = Color(0xFF061D63);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lightBg = Color(0xFFF7F9FC);

  // Semantic Design Tokens
  static const Color primary = Color(0xFF0755D8);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFEEF0FF);
  static const Color onPrimaryContainer = Color(0xFF061D63);

  static const Color secondary = Color(0xFF0877F2);
  static const Color onSecondary = Color(0xFF0F0F0F);
  static const Color secondaryContainer = Color(0xFFE2F3FF);
  static const Color onSecondaryContainer = Color(0xFF061D63);

  static const Color accent = Color(0xFF36A9F4);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7F9FC);
  static const Color surfaceContainer = Color(0xFFEFF1F4);
  static const Color surfaceContainerHigh = Color(0xFFE0E3E6);

  static const Color onSurface = Color(0xFF061D63);
  static const Color onSurfaceVariant = Color(0xFF434654);

  static const Color outline = Color(0xFF8D90A0);
  static const Color outlineVariant = Color(0xFFDFE2F3);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);

  // Splash Screen 5-layer SVG wave colors & opacities
  static const Color waveLayer1 = Color(0x6655BCEB); // 40% (#55BCEB)
  static const Color waveLayer2 = Color(0x9936A9F4); // 60% (#36A9F4)
  static const Color waveLayer3 = Color(0xD90877F2); // 85% (#0877F2)
  static const Color waveLayer4 = Color(0xFF0755D8); // 100% (#0755D8)
  static const Color waveLayer5 = Color(0xFF061D63); // 100% (#061D63)
}
