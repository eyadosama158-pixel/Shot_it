import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'app/app_router.dart';
import 'core/constants/app_colors.dart';

import 'data/services/product_service.dart';
import 'data/repositories/product_repository.dart';

import 'logic/cubits/product/product_cubit.dart';
import 'logic/cubits/cart/cart_cubit.dart';
import 'logic/cubits/auth/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ShotItApp());
}

class ShotItApp extends StatelessWidget {
  const ShotItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ProductService>(create: (_) => JsonProductService()),

        ProxyProvider<ProductService, ProductRepository>(
          update: (_, service, _) => ProductRepository(service),
        ),
      ],

      child: MultiBlocProvider(
        providers: [
          BlocProvider<ProductCubit>(
            create: (context) =>
                ProductCubit(context.read<ProductRepository>()),
          ),

          BlocProvider<CartCubit>(create: (_) => CartCubit()),

          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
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
