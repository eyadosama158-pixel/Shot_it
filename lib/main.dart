import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'app/app_router.dart';
import 'core/database/hive_initializer.dart';
import 'core/theme/app_theme.dart';
import 'logic/cubits/theme/theme_cubit.dart';

import 'data/local/hive_order_cart_local_data_source.dart';
import 'data/repositories/cart_repository.dart';
import 'data/repositories/customer_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/services/product_service.dart';

import 'logic/cubits/auth/auth_cubit.dart';
import 'logic/cubits/auth/auth_state.dart';
import 'logic/cubits/cart/cart_cubit.dart';
import 'logic/cubits/customer/customer_cubit.dart';
import 'logic/cubits/order/order_cubit.dart';
import 'logic/cubits/product/product_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await HiveInitializer.init();

  // Load the saved theme preference before showing the first frame so the app
  // never flashes the wrong theme.
  final initialThemeMode = await ThemeCubit.loadInitialMode();

  runApp(ShotItApp(initialThemeMode: initialThemeMode));
}

class ShotItApp extends StatelessWidget {
  const ShotItApp({super.key, required this.initialThemeMode});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ProductService>(create: (_) => ApiProductService()),
        ProxyProvider<ProductService, ProductRepository>(
          update: (_, service, _) => ProductRepository(service),
        ),
        Provider<CustomerRepository>(create: (_) => CustomerRepository()),
        Provider<CartLocalDataSource>(create: (_) => CartLocalDataSource()),
        Provider<OrderLocalDataSource>(create: (_) => OrderLocalDataSource()),
        ProxyProvider<CartLocalDataSource, CartRepository>(
          update: (_, local, _) => CartRepository(local),
        ),
        ProxyProvider<OrderLocalDataSource, OrderRepository>(
          update: (_, local, _) => OrderRepository(local),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(initialMode: initialThemeMode),
          ),
          BlocProvider<ProductCubit>(
            create: (context) =>
                ProductCubit(context.read<ProductRepository>()),
          ),
          BlocProvider<CartCubit>(
            create: (context) => CartCubit(context.read<CartRepository>()),
          ),
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider<CustomerCubit>(
            create: (context) =>
                CustomerCubit(context.read<CustomerRepository>()),
          ),
          BlocProvider<OrderCubit>(
            create: (context) => OrderCubit(context.read<OrderRepository>()),
          ),
        ],
        child: const _AppBootstrap(),
      ),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<CustomerCubit>().start();
        context.read<CartCubit>().loadForCurrentUser();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => curr.runtimeType != prev.runtimeType,
      listener: (context, state) {
        final customerCubit = context.read<CustomerCubit>();
        final cartCubit = context.read<CartCubit>();
        if (state is AuthAuthenticated) {
          customerCubit.start();
          cartCubit.loadForCurrentUser();
        } else if (state is AuthUnauthenticated || state is AuthInitial) {
          customerCubit.clearForSignOut();
          cartCubit.clearInMemoryOnly(); // do not delete saved cart/orders
        }
      },
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'Shot It Sneaker Store',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
