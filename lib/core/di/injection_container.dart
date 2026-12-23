import 'package:abeltech_assignment/features/products/data/datasource/product_local_datasource.dart';
import 'package:abeltech_assignment/features/products/data/datasource/product_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce/hive.dart';

import '../network/dio_client.dart';


import '../../features/products/data/repositories/product_repository_impl.dart';

import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_products.dart';
import '../../features/products/domain/usecases/get_product_details.dart';

import '../../features/products/presentation/bloc/product_bloc.dart';
import '../../features/products/presentation/bloc/product_details_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies(Box<String> productsBox) async {
  sl.registerLazySingleton<Dio>(() => DioClient.create());

  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(box: productsBox),
  );

  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetProducts(sl()));
  sl.registerLazySingleton(() => GetProductDetails(sl()));

  sl.registerFactory(() => ProductBloc(getProducts: sl()));

  sl.registerFactory(
    () => ProductDetailsBloc(getProductDetails: sl()),
  );
}