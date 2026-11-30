import 'package:flutter/material.dart';

/// Reusable staggered entrance wrapper that applies Fade + Slide or Scale
/// based on intervals of an [AnimationController].
class StaggeredFadeSlide extends StatelessWidget {
  final Animation<double> controller;
  final double startInterval;
  final double endInterval;
  final Offset slideOffset;
  final bool enableScale;
  final double startScale;
  final Widget child;

  const StaggeredFadeSlide({
    super.key,
    required this.controller,
    required this.startInterval,
    required this.endInterval,
    this.slideOffset = const Offset(0, 0.25),
    this.enableScale = false,
    this.startScale = 0.85,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Respect reduced-motion system accessibility
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      return child;
    }

    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(
        startInterval,
        endInterval,
        curve: Curves.easeOutCubic,
      ),
    );

    final opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    final slideAnimation = Tween<Offset>(begin: slideOffset, end: Offset.zero).animate(curved);

    Widget result = child;

    if (enableScale) {
      final scaleAnimation = Tween<double>(begin: startScale, end: 1.0).animate(curved);
      result = ScaleTransition(
        scale: scaleAnimation,
        child: result,
      );
    }

    if (slideOffset != Offset.zero) {
      result = SlideTransition(
        position: slideAnimation,
        child: result,
      );
    }

    return FadeTransition(
      opacity: opacityAnimation,
      child: result,
    );
  }
}
