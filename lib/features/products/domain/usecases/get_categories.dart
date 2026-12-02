import '../repositories/product_repository.dart';

/// Use case untuk mengambil daftar kategori produk yang tersedia.
class GetCategories {
  const GetCategories(this._repository);

  final ProductRepository _repository;

  Future<List<String>> call() {
    return _repository.getCategories();
  }
}
