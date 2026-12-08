import 'package:flutter/material.dart';

class AppDimensions {
  AppDimensions._();

  // Spacing tokens
  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 12.0;
  static const double gutterLg = 16.0;
  static const double gutterXl = 24.0;
  static const double section = 28.0;
  static const double pageMargin = 20.0;

  // Radii
  static const double radiusSm = 8.0;
  static const double radiusDefault = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0;

  // Shadows
  static const List<BoxShadow> primaryButtonShadow = [
    BoxShadow(
      color: Color.fromRGBO(7, 85, 216, 0.35),
      offset: Offset(0, 8),
      blurRadius: 20,
      spreadRadius: -4,
    ),
  ];

  static const List<BoxShadow> promoBannerShadow = [
    BoxShadow(
      color: Color.fromRGBO(7, 85, 216, 0.35),
      offset: Offset(0, 12),
      blurRadius: 28,
      spreadRadius: -6,
    ),
  ];

  static const List<BoxShadow> elevatedCardShadow = [
    BoxShadow(
      color: Color.fromRGBO(6, 29, 99, 0.08),
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: -4,
    ),
  ];

  static const List<BoxShadow> bottomNavShadow = [
    BoxShadow(
      color: Color.fromRGBO(6, 29, 99, 0.06),
      offset: Offset(0, -8),
      blurRadius: 24,
      spreadRadius: -4,
    ),
  ];
}

class AppAssets {
  AppAssets._();

  static const String logo = 'assets/images/logo/shot_it_logo.png';
  static const String promoBanner =
      'assets/images/banners/promo_banner_sneaker.jpg';
  static const String sneakerAeroPulse =
      'assets/images/products/sneaker_aero_pulse.jpg';
  static const String sneakerCourtGlide =
      'assets/images/products/sneaker_court_glide.jpg';
  static const String sneakerVelocityCarbon =
      'assets/images/products/sneaker_velocity_pro.jpg';
  static const String sneakerStreetFlux =
      'assets/images/products/sneaker_street_flux.jpg';
}
