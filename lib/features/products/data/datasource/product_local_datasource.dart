import 'dart:convert';

import 'package:abeltech_assignment/features/products/data/model/product_model.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../core/error/exceptions.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);

  Future<List<ProductModel>> getCachedProducts();

  Future<void> cacheProductDetails(ProductModel product);

  Future<ProductModel?> getCachedProductDetails(int id);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final Box<String> box;

  ProductLocalDataSourceImpl({required this.box});

  static const String productsKey = 'cached_products';

  String _productKey(int id) => 'product_$id';

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final jsonString = jsonEncode(
        products.map((product) => product.toJson()).toList(),
      );

      await box.put(productsKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache products: $e');
    }
  }

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final cachedData = box.get(productsKey);

      if (cachedData == null) {
        return [];
      }

      final decodedData = jsonDecode(cachedData);

      if (decodedData is! List) {
        throw const FormatException('Invalid cached products format');
      }

      return decodedData.map((product) {
        if (product is! Map<String, dynamic>) {
          throw const FormatException('Invalid cached product');
        }

        return ProductModel.fromJson(product);
      }).toList();
    } catch (e) {
      throw CacheException('Failed to retrieve cached products: $e');
    }
  }

  @override
  Future<void> cacheProductDetails(ProductModel product) async {
    try {
      final jsonString = jsonEncode(product.toJson());

      await box.put(_productKey(product.id), jsonString);
    } catch (e) {
      throw CacheException('Failed to cache product details: $e');
    }
  }

  @override
  Future<ProductModel?> getCachedProductDetails(int id) async {
    try {
      final cachedData = box.get(_productKey(id));

      if (cachedData == null) {
        return null;
      }

      final decodedData = jsonDecode(cachedData);

      if (decodedData is! Map<String, dynamic>) {
        throw const FormatException('Invalid cached product details');
      }

      return ProductModel.fromJson(decodedData);
    } catch (e) {
      throw CacheException('Failed to retrieve product details: $e');
    }
  }
}