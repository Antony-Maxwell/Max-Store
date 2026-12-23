import 'package:abeltech_assignment/features/products/data/datasource/product_local_datasource.dart';
import 'package:abeltech_assignment/features/products/data/datasource/product_remote_datasource.dart';
import 'package:abeltech_assignment/features/products/data/model/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:abeltech_assignment/core/error/exceptions.dart';
import 'package:abeltech_assignment/features/products/data/repositories/product_repository_impl.dart';

class MockRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

class MockLocalDataSource extends Mock
    implements ProductLocalDataSource {}

void main() {
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late ProductRepositoryImpl repository;

  final testProduct = ProductModel(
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

  final testProducts = [testProduct];

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();

    repository = ProductRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
  });

  test('returns remote products and caches them', () async {
    when(() => remoteDataSource.getProducts())
        .thenAnswer((_) async => testProducts);

    when(() => localDataSource.cacheProducts(testProducts))
        .thenAnswer((_) async {});

    final result = await repository.getProducts();

    expect(result, testProducts);

    verify(() => remoteDataSource.getProducts()).called(1);
    verify(() => localDataSource.cacheProducts(testProducts)).called(1);
  });

  test('returns cached products when API fails', () async {
    when(() => remoteDataSource.getProducts()).thenThrow(
      const ServerException('API unavailable'),
    );

    when(() => localDataSource.getCachedProducts())
        .thenAnswer((_) async => testProducts);

    final result = await repository.getProducts();

    expect(result, testProducts);

    verify(() => localDataSource.getCachedProducts()).called(1);
  });

  test('returns cached product details when API fails', () async {
  when(() => remoteDataSource.getProductDetails(1)).thenThrow(
    const ServerException('API unavailable'),
  );

  when(() => localDataSource.getCachedProductDetails(1))
      .thenAnswer((_) async => testProduct);

  final result = await repository.getProductDetails(1);

  expect(result, testProduct);

  verify(() => localDataSource.getCachedProductDetails(1))
      .called(1);
});

test('throws exception when API fails and no cached details exist',
    () async {
  when(() => remoteDataSource.getProductDetails(1)).thenThrow(
    const ServerException('API unavailable'),
  );

  when(() => localDataSource.getCachedProductDetails(1))
      .thenAnswer((_) async => null);

  expect(
    () => repository.getProductDetails(1),
    throwsA(isA<ServerException>()),
  );
});

test('returns remote products even when caching fails', () async {
  when(() => remoteDataSource.getProducts())
      .thenAnswer((_) async => testProducts);

  when(() => localDataSource.cacheProducts(testProducts))
      .thenThrow(const CacheException('Cache write failed'));

  final result = await repository.getProducts();

  expect(result, testProducts);
});
}