import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale for the app.
///
/// Colours are intentionally omitted so text inherits the active theme's
/// `onSurface` colour. Call sites that need a specific colour should use
/// `copyWith(color: context.colors.…)`.
class AppTypography {
  AppTypography._();

  // Display & Headlines (Mulish)
  static TextStyle get displayLg => GoogleFonts.mulish(
    fontSize: 36,
    height: 44 / 36,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w800,
  );

  static TextStyle get displayLgMobile => GoogleFonts.mulish(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w800,
  );

  static TextStyle get headlineLg => GoogleFonts.mulish(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get headlineMd => GoogleFonts.mulish(
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.15,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get headlineSm => GoogleFonts.mulish(
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
  );

  // Title, Body, Labels (Instrument Sans)
  static TextStyle get titleLg => GoogleFonts.instrumentSans(
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get titleMd => GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get bodyLg => GoogleFonts.instrumentSans(
    fontSize: 15,
    height: 22 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get bodyMd => GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get bodySm => GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get labelLg => GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get labelMd => GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get labelSm => GoogleFonts.instrumentSans(
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.25,
    fontWeight: FontWeight.w600,
  );

  // Mono for SKU / counts
  static TextStyle get monoSm => GoogleFonts.splineSansMono(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );
}
