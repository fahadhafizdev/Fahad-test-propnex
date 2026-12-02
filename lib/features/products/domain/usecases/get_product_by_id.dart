import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case untuk mengambil detail satu produk berdasarkan ID.
class GetProductById {
  const GetProductById(this._repository);

  final ProductRepository _repository;

  Future<Product> call(int id) {
    return _repository.getProductById(id);
  }
}
