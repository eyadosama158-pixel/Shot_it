import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  // Display & Headlines (Mulish)
  static TextStyle displayLg = GoogleFonts.mulish(
    fontSize: 36,
    height: 44 / 36,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w800,
    color: AppColors.onSurface,
  );

  static TextStyle displayLgMobile = GoogleFonts.mulish(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w800,
    color: AppColors.onSurface,
  );

  static TextStyle headlineLg = GoogleFonts.mulish(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static TextStyle headlineMd = GoogleFonts.mulish(
    fontSize: 20,
    height: 26 / 20,
    letterSpacing: -0.15,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static TextStyle headlineSm = GoogleFonts.mulish(
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  // Title, Body, Labels (Instrument Sans)
  static TextStyle titleLg = GoogleFonts.instrumentSans(
    fontSize: 16,
    height: 22 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle titleMd = GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle bodyLg = GoogleFonts.instrumentSans(
    fontSize: 15,
    height: 22 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static TextStyle bodyMd = GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static TextStyle bodySm = GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle labelLg = GoogleFonts.instrumentSans(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle labelMd = GoogleFonts.instrumentSans(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle labelSm = GoogleFonts.instrumentSans(
    fontSize: 11,
    height: 14 / 11,
    letterSpacing: 0.25,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  // Mono for SKU / counts
  static TextStyle monoSm = GoogleFonts.splineSansMono(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );
}
