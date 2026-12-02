import '../../domain/entities/product.dart';
import '../../domain/entities/product_page.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

/// Implementasi repository produk yang mendelegasikan operasi ke remote data source.
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({required this._remoteDataSource});

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<ProductPage> getProducts({int limit = 10, int skip = 0}) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductPage> searchProducts(
    String query, {
    int limit = 10,
    int skip = 0,
  }) {
    return _remoteDataSource.searchProducts(query, limit: limit, skip: skip);
  }

  @override
  Future<List<String>> getCategories() {
    return _remoteDataSource.getCategories();
  }

  @override
  Future<Product> getProductById(int id) {
    return _remoteDataSource.getProductById(id);
  }

  @override
  Future<Product> addProduct({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) {
    return _remoteDataSource.addProduct(
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );
  }

  @override
  Future<Product> updateProduct(
    int id, {
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) {
    return _remoteDataSource.updateProduct(
      id,
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );
  }

  @override
  Future<void> deleteProduct(int id) {
    return _remoteDataSource.deleteProduct(id);
  }
}
