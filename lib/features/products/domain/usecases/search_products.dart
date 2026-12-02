import '../entities/product_page.dart';
import '../repositories/product_repository.dart';

/// Use case untuk mencari produk berdasarkan kata kunci.
class SearchProducts {
  const SearchProducts(this._repository);

  final ProductRepository _repository;

  Future<ProductPage> call(String query, {int limit = 10, int skip = 0}) {
    return _repository.searchProducts(query, limit: limit, skip: skip);
  }
}
