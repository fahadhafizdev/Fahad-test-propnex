import '../repositories/product_repository.dart';

/// Use case untuk menghapus produk berdasarkan ID.
class DeleteProduct {
  const DeleteProduct(this._repository);

  final ProductRepository _repository;

  Future<void> call(int id) {
    return _repository.deleteProduct(id);
  }
}
