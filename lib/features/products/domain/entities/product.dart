import 'package:flutter/foundation.dart';

/// Representasi file gambar produk hasil pilihan pengguna.
class ProductImageFile {
  const ProductImageFile({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;

  int get sizeInBytes => bytes.length;
}

/// Entitas domain utama untuk produk katalog.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    this.localImageBytes,
    this.isLocalOnly = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int stock;
  final String thumbnail;
  final Uint8List? localImageBytes;
  final bool isLocalOnly;

  bool get hasAnyImage =>
      (localImageBytes != null && localImageBytes!.isNotEmpty) ||
      thumbnail.trim().isNotEmpty;

  Product copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    double? price,
    double? rating,
    int? stock,
    String? thumbnail,
    Uint8List? localImageBytes,
    bool clearLocalImage = false,
    bool? isLocalOnly,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      thumbnail: thumbnail ?? this.thumbnail,
      localImageBytes: clearLocalImage
          ? null
          : (localImageBytes ?? this.localImageBytes),
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.category == category &&
        other.price == price &&
        other.rating == rating &&
        other.stock == stock &&
        other.thumbnail == thumbnail &&
        listEquals(other.localImageBytes, localImageBytes) &&
        other.isLocalOnly == isLocalOnly;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        category,
        price,
        rating,
        stock,
        thumbnail,
        localImageBytes == null ? null : Object.hashAll(localImageBytes!),
        isLocalOnly,
      );
}
