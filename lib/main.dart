import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'app/app_router.dart';
import 'core/constants/app_colors.dart';
import 'core/database/hive_initializer.dart';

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

  runApp(const ShotItApp());
}

class ShotItApp extends StatelessWidget {
  const ShotItApp({super.key});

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
          BlocProvider<ProductCubit>(
            create: (context) => ProductCubit(context.read<ProductRepository>()),
          ),
          BlocProvider<CartCubit>(
            create: (context) => CartCubit(context.read<CartRepository>()),
          ),
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider<CustomerCubit>(
            create: (context) => CustomerCubit(context.read<CustomerRepository>()),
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
      child: MaterialApp.router(
        title: 'Shot It Sneaker Store',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
          scaffoldBackgroundColor: AppColors.surface,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
