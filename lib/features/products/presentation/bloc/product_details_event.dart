import 'package:equatable/equatable.dart';

abstract class ProductDetailsEvent extends Equatable {
  const ProductDetailsEvent();

  @override
  List<Object?> get props => [];
}

class FetchProductDetails extends ProductDetailsEvent {
  final int productId;

  const FetchProductDetails(this.productId);

  @override
  List<Object?> get props => [productId];
}

class RetryFetchProductDetails extends ProductDetailsEvent {
  final int productId;

  const RetryFetchProductDetails(this.productId);

  @override
  List<Object?> get props => [productId];
}