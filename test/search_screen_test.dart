import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shot_it/data/models/product_model.dart';
import 'package:shot_it/data/repositories/product_repository.dart';
import 'package:shot_it/data/services/product_service.dart';
import 'package:shot_it/logic/cubits/product/product_cubit.dart';
import 'package:shot_it/presentation/screens/search/search_screen.dart';

class _FakeProductService implements ProductService {
  _FakeProductService(this.products);

  final List<ProductModel> products;

  @override
  Future<List<ProductModel>> fetchProducts() async => products;

  @override
  Future<ProductModel?> fetchProductById(String id) async {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}

void main() {
  testWidgets('search exposes category and sort controls without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cubit = ProductCubit(
      ProductRepository(
        _FakeProductService(const [
          ProductModel(
            id: '1',
            name: 'Air Jordan 1',
            brand: 'Nike',
            price: 200,
            silhouette: 'Air Jordan 1',
            gender: ['men'],
            released: '01-15-2020',
          ),
          ProductModel(
            id: '2',
            name: 'Dunk Low',
            brand: 'Nike',
            price: 100,
            silhouette: 'Dunk Low',
            gender: ['men'],
            released: '12-10-2023',
          ),
        ]),
      ),
    );
    addTearDown(cubit.close);
    await cubit.loadProducts();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ProductCubit>.value(
          value: cubit,
          child: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Silhouette'), findsOneWidget);
    expect(find.text('Sort'), findsOneWidget);
  });

  testWidgets('opening search with a category pre-selects it', (tester) async {
    final cubit = ProductCubit(
      ProductRepository(
        _FakeProductService(const [
          ProductModel(
            id: '1',
            name: 'Air Jordan 1',
            brand: 'Nike',
            price: 200,
            silhouette: 'Air Jordan 1',
            gender: ['men'],
            released: '01-15-2020',
          ),
          ProductModel(
            id: '2',
            name: 'Dunk Low',
            brand: 'Nike',
            price: 100,
            silhouette: 'Dunk Low',
            gender: ['men'],
            released: '12-10-2023',
          ),
        ]),
      ),
    );
    addTearDown(cubit.close);
    await cubit.loadProducts();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ProductCubit>.value(
          value: cubit,
          child: const SearchScreen(initialCategory: 'Basketball'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final state = cubit.state as ProductLoaded;
    expect(state.selectedCategory, 'Basketball');
    expect(state.visibleProducts.map((product) => product.id), ['1']);
  });
}
