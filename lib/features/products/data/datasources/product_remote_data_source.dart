import 'package:http/http.dart' as http;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/api_service.dart';
import '../../domain/entities/product.dart';
import '../models/product_model.dart';
import '../models/product_page_model.dart';

/// Sumber data remote untuk operasi produk melalui HTTP API.
abstract interface class ProductRemoteDataSource {
  Future<ProductPageModel> getProducts({
    int limit = ApiConstants.defaultPageLimit,
    int skip = ApiConstants.defaultPageSkip,
  });

  Future<ProductPageModel> searchProducts(
    String query, {
    int limit = ApiConstants.defaultPageLimit,
    int skip = ApiConstants.defaultPageSkip,
  });

  Future<List<String>> getCategories();

  Future<ProductModel> getProductById(int id);

  Future<ProductModel> addProduct({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  });

  Future<ProductModel> updateProduct(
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

/// Implementasi remote data source produk menggunakan [ApiService].
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl({required this._api});

  final ApiService _api;

  @override
  Future<ProductPageModel> getProducts({
    int limit = ApiConstants.defaultPageLimit,
    int skip = ApiConstants.defaultPageSkip,
  }) async {
    final data = await _api.get(
      ApiConstants.productsEndpoint,
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return ProductPageModel.fromJson(data, limit: limit, skip: skip);
  }

  @override
  Future<ProductPageModel> searchProducts(
    String query, {
    int limit = ApiConstants.defaultPageLimit,
    int skip = ApiConstants.defaultPageSkip,
  }) async {
    final data = await _api.get(
      ApiConstants.productSearchEndpoint,
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
    );
    return ProductPageModel.fromJson(data, limit: limit, skip: skip);
  }

  @override
  Future<List<String>> getCategories() async {
    final data = await _api.get(ApiConstants.categoryListEndpoint);
    if (data is! List) {
      throw const ParseException('Unexpected response format for categories.');
    }

    final categories = <String>[];
    for (final item in data) {
      if (item is! String) {
        throw const ParseException('Invalid category item in response.');
      }
      final trimmed = item.trim();
      if (trimmed.isNotEmpty) {
        categories.add(trimmed);
      }
    }
    return categories;
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final data = await _api.get('${ApiConstants.productsEndpoint}/$id');
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Unexpected response format for product.');
    }
    return ProductModel.fromJson(data);
  }

  @override
  Future<ProductModel> addProduct({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) async {
    final payload = _buildMultipartPayload(
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );

    final data = await _api.postMultipart(
      ApiConstants.addProductEndpoint,
      fields: payload.fields,
      files: payload.files,
    );

    if (data is! Map<String, dynamic>) {
      throw const ParseException('Unexpected response format for add product.');
    }

    final parsed = ProductModel.fromJson(data);
    return ProductModel.fromEntity(
      parsed.copyWith(
        title: parsed.title.isEmpty ? title : parsed.title,
        category: parsed.category.isEmpty ? category : parsed.category,
        description: parsed.description.isEmpty
            ? description
            : parsed.description,
        price: data.containsKey('price') ? parsed.price : price,
        stock: data.containsKey('stock') ? parsed.stock : stock,
        localImageBytes: image?.bytes,
        isLocalOnly: true,
      ),
    );
  }

  @override
  Future<ProductModel> updateProduct(
    int id, {
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) async {
    final payload = _buildMultipartPayload(
      title: title,
      price: price,
      category: category,
      description: description,
      stock: stock,
      image: image,
    );

    final data = await _api.putMultipart(
      '${ApiConstants.productsEndpoint}/$id',
      fields: payload.fields,
      files: payload.files,
    );

    if (data is! Map<String, dynamic>) {
      throw const ParseException(
        'Unexpected response format for update product.',
      );
    }

    final parsed = ProductModel.fromJson(data);
    return ProductModel.fromEntity(
      parsed.copyWith(
        id: parsed.id == 0 ? id : parsed.id,
        title: parsed.title.isEmpty ? title : parsed.title,
        category: parsed.category.isEmpty ? category : parsed.category,
        description: parsed.description.isEmpty
            ? description
            : parsed.description,
        price: data.containsKey('price') ? parsed.price : price,
        stock: data.containsKey('stock') ? parsed.stock : stock,
        localImageBytes: image?.bytes,
      ),
    );
  }

  @override
  Future<void> deleteProduct(int id) async {
    await _api.delete('${ApiConstants.productsEndpoint}/$id');
  }

  ({Map<String, String> fields, List<http.MultipartFile> files})
  _buildMultipartPayload({
    required String title,
    required double price,
    required String category,
    required String description,
    required int stock,
    ProductImageFile? image,
  }) {
    final fields = {
      'title': title,
      'price': price.toString(),
      'category': category,
      'description': description,
      'stock': stock.toString(),
    };
    final files = image == null
        ? const <http.MultipartFile>[]
        : [
            http.MultipartFile.fromBytes(
              'thumbnail',
              image.bytes,
              filename: image.filename,
            ),
          ];
    return (fields: fields, files: files);
  }
}
