import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/product_page.dart';
import 'product_model.dart';

/// Model data halaman produk untuk parsing respons daftar produk dan pagination.
class ProductPageModel extends ProductPage {
  const ProductPageModel({
    required super.items,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory ProductPageModel.fromJson(
    dynamic data, {
    required int limit,
    required int skip,
  }) {
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Unexpected response format for products.');
    }

    final rawItems = data['products'];
    if (rawItems is! List) {
      throw const ParseException('Missing products list in response.');
    }

    final items = rawItems.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const ParseException('Invalid product item in response.');
      }
      return ProductModel.fromJson(item);
    }).toList();

    final total = (data['total'] as num?)?.toInt() ?? (skip + items.length);
    final resolvedSkip = (data['skip'] as num?)?.toInt() ?? skip;
    final resolvedLimit = (data['limit'] as num?)?.toInt() ?? limit;

    return ProductPageModel(
      items: items,
      total: total,
      skip: resolvedSkip,
      limit: resolvedLimit,
    );
  }
}
