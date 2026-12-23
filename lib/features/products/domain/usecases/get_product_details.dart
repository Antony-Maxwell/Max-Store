import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetails {
  final ProductRepository repository;

  const GetProductDetails(this.repository);

  Future<Product> call(int id) {
    return repository.getProductDetails(id);
  }
}