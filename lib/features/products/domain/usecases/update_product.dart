import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case untuk memperbarui data dan foto produk yang sudah ada.
class UpdateProduct {
  const UpdateProduct(this._repository);

  final ProductRepository _repository;

  Future<Product> call(
    int id, {
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) {
    return _repository.updateProduct(
      id,
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );
  }
}
