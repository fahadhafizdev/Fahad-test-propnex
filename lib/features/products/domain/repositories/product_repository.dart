import '../entities/product.dart';
import '../entities/product_page.dart';

/// Kontrak abstrak repository produk pada layer domain.
abstract interface class ProductRepository {
  Future<ProductPage> getProducts({int limit = 10, int skip = 0});

  Future<ProductPage> searchProducts(
    String query, {
    int limit = 10,
    int skip = 0,
  });

  Future<List<String>> getCategories();

  Future<Product> getProductById(int id);

  Future<Product> addProduct({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  });

  Future<Product> updateProduct(
    int id, {
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  });

  Future<void> deleteProduct(int id);
}
