import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:abeltech_assignment/core/error/exceptions.dart';
import 'package:abeltech_assignment/features/products/domain/entities/product.dart';
import 'package:abeltech_assignment/features/products/domain/usecases/get_product_details.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_details_bloc.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_details_event.dart';
import 'package:abeltech_assignment/features/products/presentation/bloc/product_details_state.dart';

class MockGetProductDetails extends Mock
    implements GetProductDetails {}

void main() {
  late MockGetProductDetails mockGetProductDetails;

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
    mockGetProductDetails = MockGetProductDetails();
  });

  blocTest<ProductDetailsBloc, ProductDetailsState>(
    'emits loading and loaded when product details are fetched',
    build: () {
      when(() => mockGetProductDetails(1))
          .thenAnswer((_) async => testProduct);

      return ProductDetailsBloc(
        getProductDetails: mockGetProductDetails,
      );
    },
    act: (bloc) => bloc.add(FetchProductDetails(1)),
    expect: () => [
      ProductDetailsLoading(),
      const ProductDetailsLoaded(testProduct),
    ],
  );

  blocTest<ProductDetailsBloc, ProductDetailsState>(
    'emits loading and error when fetching product details fails',
    build: () {
      when(() => mockGetProductDetails(1)).thenThrow(
        const ServerException('Product not found'),
      );

      return ProductDetailsBloc(
        getProductDetails: mockGetProductDetails,
      );
    },
    act: (bloc) => bloc.add(FetchProductDetails(1)),
    expect: () => [
      ProductDetailsLoading(),
      const ProductDetailsError('Product not found'),
    ],
  );
}