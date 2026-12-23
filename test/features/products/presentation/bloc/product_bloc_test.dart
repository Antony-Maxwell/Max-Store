import 'package:abeltech_assignment/core/error/exceptions.dart';
import 'package:abeltech_assignment/features/products/domain/entities/product.dart';
import 'package:abeltech_assignment/features/products/domain/usecases/get_products.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_bloc.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_event.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';


class MockGetProducts extends Mock implements GetProducts {}

void main() {
  late MockGetProducts mockGetProducts;

  const testProduct = Product(
    id: 1,
    title: 'Test Product',
    description: 'Test description',
    price: 99.99,
    discountPercentage: 10,
    rating: 4.5,
    stock: 20,
    brand: 'Test Brand',
    category: 'beauty',
    thumbnail: 'https://example.com/image.png',
    images: ['https://example.com/image.png'],
  );

  setUp(() {
    mockGetProducts = MockGetProducts();
  });

  blocTest<ProductBloc, ProductState>(
    'emits loading and loaded when products are fetched successfully',
    build: () {
      when(() => mockGetProducts())
          .thenAnswer((_) async => [testProduct]);

      return ProductBloc(getProducts: mockGetProducts);
    },
    act: (bloc) => bloc.add(FetchProducts()),
    expect: () => [
      ProductLoading(),
      const ProductLoaded([testProduct]),
    ],
  );

  blocTest<ProductBloc, ProductState>(
    'emits loading and empty when no products are returned',
    build: () {
      when(() => mockGetProducts())
          .thenAnswer((_) async => []);

      return ProductBloc(getProducts: mockGetProducts);
    },
    act: (bloc) => bloc.add(FetchProducts()),
    expect: () => [
      ProductLoading(),
      ProductEmpty(),
    ],
  );

  blocTest<ProductBloc, ProductState>(
    'emits loading and error when fetching products fails',
    build: () {
      when(() => mockGetProducts()).thenThrow(
        const ServerException('Unable to fetch products'),
      );

      return ProductBloc(getProducts: mockGetProducts);
    },
    act: (bloc) => bloc.add(FetchProducts()),
    expect: () => [
      ProductLoading(),
      const ProductError('Unable to fetch products'),
    ],
  );
}