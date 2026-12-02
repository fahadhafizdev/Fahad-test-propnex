import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case untuk menambahkan produk baru beserta foto opsional.
class AddProduct {
  const AddProduct(this._repository);

  final ProductRepository _repository;

  Future<Product> call({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) {
    return _repository.addProduct(
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );
  }
}
