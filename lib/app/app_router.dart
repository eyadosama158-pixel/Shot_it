import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:shot_it/core/constants/app_dimensions.dart';
import 'package:shot_it/core/constants/app_typography.dart';
import 'package:shot_it/core/theme/app_palette.dart';
import 'package:shot_it/data/models/delivery_address_model.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/data/repositories/location_repository.dart';
import 'package:shot_it/data/services/location_service.dart';
import 'package:shot_it/data/services/nominatim_service.dart';
import 'package:shot_it/logic/cubits/location/location_cubit.dart';
import 'package:shot_it/presentation/screens/location/location_picker_screen.dart';

import 'package:shot_it/presentation/screens/splash/splash_screen.dart';
import 'package:shot_it/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:shot_it/presentation/screens/auth/login_screen.dart';
import 'package:shot_it/presentation/screens/auth/register_screen.dart';
import 'package:shot_it/presentation/screens/auth/forgot_password_screen.dart';
import 'package:shot_it/presentation/screens/auth/verify_code_screen.dart';

import 'package:shot_it/presentation/screens/home/home_screen.dart';
import 'package:shot_it/presentation/screens/categories/categories_screen.dart';
import 'package:shot_it/presentation/screens/search/search_screen.dart';
import 'package:shot_it/presentation/screens/cart/shopping_cart_screen.dart';
import 'package:shot_it/presentation/screens/checkout/checkout_screen.dart';
import 'package:shot_it/presentation/screens/checkout/order_details_screen.dart';
import 'package:shot_it/presentation/screens/orders/order_history_screen.dart';
import 'package:shot_it/presentation/screens/profile/profile_screen.dart';
import 'package:shot_it/presentation/screens/product_details/product_details_screen.dart';
import 'package:shot_it/presentation/widgets/main_shell_layout.dart';

class AuthRefreshStream extends ChangeNotifier {
  AuthRefreshStream() {
    FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final AuthRefreshStream _authRefreshStream = AuthRefreshStream();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  refreshListenable: _authRefreshStream,

  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final location = state.matchedLocation;

    const publicRoutes = [
      '/splash',
      '/onboarding',
      '/login',
      '/register',
      '/forgot-password',
      '/verify-code',
    ];

    final isPublicRoute = publicRoutes.contains(location);
    final isAuthenticated = user != null && user.emailVerified;

    if (!isAuthenticated) {
      if (isPublicRoute) return null;
      return '/login';
    }

    if (location == '/login' ||
        location == '/register' ||
        location == '/forgot-password' ||
        location == '/verify-code') {
      return '/home';
    }

    return null;
  },

  errorBuilder: (context, state) => Scaffold(
    backgroundColor: context.colors.surface,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.pageMargin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: context.colors.error,
            ),
            const SizedBox(height: AppDimensions.gutterMd),
            Text('Page Not Found', style: AppTypography.headlineMd),
            const SizedBox(height: AppDimensions.gutterXs),
            Text(
              'The route "${state.uri}" does not exist.',
              style: AppTypography.bodySm.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.gutterXl),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
              ),
              child: Text(
                'Return to Home',
                style: AppTypography.labelLg.copyWith(
                  color: context.colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),

  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      name: 'forgotPassword',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/verify-code',
      name: 'verifyCode',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return VerifyCodeScreen(email: email);
      },
    ),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShellLayout(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/categories',
              name: 'categories',
              builder: (context, state) => const CategoriesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: '/search',
      name: 'search',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final category = state.extra;
        return SearchScreen(
          initialCategory: category is String ? category : null,
        );
      },
    ),
    GoRoute(
      path: '/cart',
      name: 'cart',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ShoppingCartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      name: 'checkout',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/order-history',
      name: 'orderHistory',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OrderHistoryScreen(),
    ),
    GoRoute(
      path: '/order/:id',
      name: 'orderDetails',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final orderId = state.pathParameters['id'] ?? '';
        final orderData = state.extra as Map<String, dynamic>?;

        return OrderDetailsScreen(orderId: orderId, orderData: orderData);
      },
    ),
    GoRoute(
      path: '/location-picker',
      name: 'locationPicker',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final initialAddress = state.extra as DeliveryAddressModel?;
        return BlocProvider<LocationCubit>(
          create: (_) => LocationCubit(
            LocationRepository(NominatimService()),
            LocationService(),
            initialAddress: initialAddress,
          ),
          child: const LocationPickerScreen(),
        );
      },
    ),
    GoRoute(
      path: '/product/:id',
      name: 'productDetails',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        final extraProduct = state.extra as ProductModel?;

        return ProductDetailsScreen(
          productId: id,
          initialProduct: extraProduct,
          heroTag: 'product-$id',
        );
      },
    ),
  ],
);
