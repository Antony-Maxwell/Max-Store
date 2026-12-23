import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_products.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;

  ProductBloc({
    required this.getProducts,
  }) : super(const ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<RetryFetchProducts>(_onRetryFetchProducts);
  }

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    await _loadProducts(emit);
  }

  Future<void> _onRetryFetchProducts(
    RetryFetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    await _loadProducts(emit);
  }

  Future<void> _loadProducts(
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    try {
      final products = await getProducts();

      if (products.isEmpty) {
        emit(const ProductEmpty());
      } else {
        emit(ProductLoaded(products));
      }
    } catch (e) {
      emit(
        ProductError(
          e.toString().replaceFirst('ServerException: ', ''),
        ),
      );
    }
  }
}