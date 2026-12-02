import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/product.dart';

/// Model data produk untuk serialisasi dan parsing JSON API.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.rating,
    required super.stock,
    required super.thumbnail,
    super.localImageBytes,
    super.isLocalOnly,
  });

  factory ProductModel.fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      price: entity.price,
      rating: entity.rating,
      stock: entity.stock,
      thumbnail: entity.thumbnail,
      localImageBytes: entity.localImageBytes,
      isLocalOnly: entity.isLocalOnly,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    try {
      return ProductModel(
        id: _parseInt(json['id'], 'id'),
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        price: _parseDouble(json['price'], 'price'),
        rating: _parseDouble(json['rating'], 'rating'),
        stock: _parseInt(json['stock'], 'stock'),
        thumbnail: json['thumbnail'] as String? ?? '',
      );
    } on TypeError catch (e) {
      throw ParseException('Invalid product payload structure.', cause: e);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': rating,
      'stock': stock,
      'thumbnail': thumbnail,
    };
  }

  static int _parseInt(Object? value, String field) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return 0;
      final parsed = num.tryParse(trimmed);
      if (parsed != null) return parsed.toInt();
    }
    throw ParseException('Invalid integer value for $field.');
  }

  static double _parseDouble(Object? value, String field) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return 0.0;
      final parsed = num.tryParse(trimmed);
      if (parsed != null) return parsed.toDouble();
    }
    throw ParseException('Invalid decimal value for $field.');
  }
}
