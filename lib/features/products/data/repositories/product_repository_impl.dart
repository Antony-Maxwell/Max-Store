import 'package:abeltech_assignment/features/products/data/datasource/product_local_datasource.dart';
import 'package:abeltech_assignment/features/products/data/datasource/product_remote_datasource.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';


class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  const ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Product>> getProducts() async {
    try {
      final products = await remoteDataSource.getProducts();

      // Cache failure should not block successful API data.
      try {
        await localDataSource.cacheProducts(products);
      } on CacheException {
        // Continue with the remote response.
      }

      return products;
    } on ServerException {
      try {
        return await localDataSource.getCachedProducts();
      } on CacheException {
        throw const ServerException(
          'Unable to fetch products. Please check your connection.',
        );
      }
    }
  }

  @override
  Future<Product> getProductDetails(int id) async {
    try {
      final product = await remoteDataSource.getProductDetails(id);

      // Cache failure should not block successful API data.
      try {
        await localDataSource.cacheProductDetails(product);
      } on CacheException {
        // Continue with the remote response.
      }

      return product;
    } on ServerException {
      try {
        final cachedProduct =
            await localDataSource.getCachedProductDetails(id);

        if (cachedProduct == null) {
          throw const ServerException(
            'Product not available offline.',
          );
        }

        return cachedProduct;
      } on CacheException {
        throw const ServerException(
          'Unable to load product details.',
        );
      }
    }
  }
}