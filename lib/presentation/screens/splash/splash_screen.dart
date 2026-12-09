import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shot_it/core/theme/app_palette.dart';
import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/presentation/widgets/five_layer_waves_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;

        if (user != null && user.emailVerified) {
          context.go('/home');
        } else {
          context.go('/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            // Top Safe Area Spacer matching Stitch: div class="h-12 w-full"
            const SizedBox(height: 48),

            // Centered Exact Shot it Logo
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.pageMargin,
                  ),
                  child: Image.asset(
                    AppAssets.logo,
                    width: 256,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Bottom Loading Indicator & Layered Blue Waves
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Loading Spinner matching Stitch: w-6 h-6 border-2 border-outline-variant border-t-primary animate-spin
                Padding(
                  padding: EdgeInsets.only(bottom: AppDimensions.gutterLg),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.colors.primary,
                      ),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                ),

                // 5-layer layered blue waves
                const FiveLayerWavesWidget(height: 192),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
