import 'package:abeltech_assignment/features/products/data/model/product_model.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();

  Future<ProductModel> getProductDetails(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;

  ProductRemoteDataSourceImpl({Dio? dio})
      : dio = dio ?? DioClient.create();

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await dio.get(ApiConstants.productsEndpoint);

      final data = response.data;

      if (data is! Map || data['products'] is! List) {
        throw const ServerException('Invalid products response');
      }

      final products = data['products'] as List;

      return products.map((product) {
        if (product is! Map<String, dynamic>) {
          throw const ServerException('Invalid product data');
        }

        return ProductModel.fromJson(product);
      }).toList();
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? 'Failed to fetch products',
      );
    } on TypeError {
      throw const ServerException('Invalid product data format');
    }
  }

  @override
  Future<ProductModel> getProductDetails(int id) async {
    try {
      final response = await dio.get(
        '${ApiConstants.productDetailsEndpoint}/$id',
      );

      if (response.data is! Map<String, dynamic>) {
        throw const ServerException('Invalid product details response');
      }

      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? 'Failed to fetch product details',
      );
    } on TypeError {
      throw const ServerException('Invalid product data format');
    }
  }
}