import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_product_details.dart';
import 'product_details_event.dart';
import 'product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  final GetProductDetails getProductDetails;

  ProductDetailsBloc({
    required this.getProductDetails,
  }) : super(const ProductDetailsInitial()) {
    on<FetchProductDetails>(_onFetchProductDetails);
    on<RetryFetchProductDetails>(_onRetryFetchProductDetails);
  }

  Future<void> _onFetchProductDetails(
    FetchProductDetails event,
    Emitter<ProductDetailsState> emit,
  ) async {
    await _loadProductDetails(event.productId, emit);
  }

  Future<void> _onRetryFetchProductDetails(
    RetryFetchProductDetails event,
    Emitter<ProductDetailsState> emit,
  ) async {
    await _loadProductDetails(event.productId, emit);
  }

  Future<void> _loadProductDetails(
    int productId,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(const ProductDetailsLoading());

    try {
      final product = await getProductDetails(productId);

      emit(ProductDetailsLoaded(product));
    } catch (e) {
      emit(
        ProductDetailsError(
          e.toString().replaceFirst('ServerException: ', ''),
        ),
      );
    }
  }
}