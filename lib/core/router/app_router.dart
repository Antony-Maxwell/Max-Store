import 'package:abeltech_assignment/features/products/presentation/pages/product_details_page.dart';
import 'package:abeltech_assignment/features/products/presentation/pages/product_list_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/products/presentation/bloc/product_bloc.dart';
import '../../features/products/presentation/bloc/product_details_bloc.dart';
import '../../features/products/presentation/bloc/product_event.dart';
import '../../features/products/presentation/bloc/product_details_event.dart';
import '../di/injection_container.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',

    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) {
          return BlocProvider(
            create: (_) => sl<ProductBloc>()..add(FetchProducts()),
            child: const ProductListPage(),
          );
        },
      ),

      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final productId = int.parse(state.pathParameters['id']!);

          return BlocProvider(
            create: (_) => sl<ProductDetailsBloc>()
              ..add(FetchProductDetails(productId)),
            child: const ProductDetailsPage(),
          );
        },
      ),
    ],
  );
}