import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/constants/api_constants.dart';
import 'core/services/api_service.dart';
import 'core/services/app_permission_service.dart';
import 'core/theme/theme.dart';
import 'features/products/data/datasources/product_remote_data_source.dart';
import 'features/products/data/repositories/product_repository_impl.dart';
import 'features/products/domain/usecases/product_usecases.dart';
import 'features/products/presentation/providers/product_provider.dart';

void main() {
  final client = http.Client();
  final api = ApiService(
    client: client,
    baseUrl: ApiConstants.baseUrl,
  );
  final remoteDataSource = ProductRemoteDataSourceImpl(api: api);
  final repository = ProductRepositoryImpl(remoteDataSource: remoteDataSource);

  final getProducts = GetProducts(repository);
  final searchProducts = SearchProducts(repository);
  final getCategories = GetCategories(repository);
  final getProductById = GetProductById(repository);
  final addProduct = AddProduct(repository);
  final updateProduct = UpdateProduct(repository);
  final deleteProduct = DeleteProduct(repository);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => api,
          dispose: (_, service) => service.dispose(),
        ),
        Provider<AppPermissionService>(
          create: (_) => const AppPermissionService(),
        ),
        Provider<GetProductById>.value(value: getProductById),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(
            getProducts: getProducts,
            searchProducts: searchProducts,
            getCategories: getCategories,
            addProduct: addProduct,
            updateProduct: updateProduct,
            deleteProduct: deleteProduct,
          ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => const App(),
      ),
    ),
  );
}
