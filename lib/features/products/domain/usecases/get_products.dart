import '../entities/product_page.dart';
import '../repositories/product_repository.dart';

/// Use case untuk mengambil daftar produk secara bertahap (pagination).
class GetProducts {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  Future<ProductPage> call({int limit = 10, int skip = 0}) {
    return _repository.getProducts(limit: limit, skip: skip);
  }
}
