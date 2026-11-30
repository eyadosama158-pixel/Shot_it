import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'app/app_router.dart';
import 'core/constants/app_colors.dart';
import 'data/services/product_service.dart';
import 'data/repositories/product_repository.dart';
import 'logic/cubits/product/product_cubit.dart';
import 'logic/cubits/cart/cart_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShotItApp());
}

class ShotItApp extends StatelessWidget {
  const ShotItApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider for Dependency Injection
    return MultiProvider(
      providers: [
        Provider<ProductService>(
          create: (_) => JsonProductService(),
        ),
        ProxyProvider<ProductService, ProductRepository>(
          update: (_, productService, _) => ProductRepository(productService),
        ),
      ],
      // Cubit for State Management
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ProductCubit>(
            create: (context) => ProductCubit(
              context.read<ProductRepository>(),
            ),
          ),
          BlocProvider<CartCubit>(
            create: (_) => CartCubit(),
          ),
        ],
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
      ),
    );
  }
}
