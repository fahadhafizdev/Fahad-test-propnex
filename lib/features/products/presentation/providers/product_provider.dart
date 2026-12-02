import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';

enum ProductStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

class ProductProvider extends ChangeNotifier {
  ProductProvider({
    required this._getProducts,
    required this._searchProducts,
    required this._getCategories,
    required this._addProduct,
    required this._updateProduct,
    required this._deleteProduct,
    this.pageSize = ApiConstants.defaultPageLimit,
    this.searchDebounceDuration = const Duration(milliseconds: 400),
  });

  final GetProducts _getProducts;
  final SearchProducts _searchProducts;
  final GetCategories _getCategories;
  final AddProduct _addProduct;
  final UpdateProduct _updateProduct;
  final DeleteProduct _deleteProduct;
  final int pageSize;
  final Duration searchDebounceDuration;

  ProductStatus _status = ProductStatus.initial;
  List<Product> _products = const [];
  List<String> _apiCategories = const [];
  String _errorMessage = '';
  String _searchQuery = '';
  Timer? _searchDebounce;
  int _requestSeq = 0;
  int _skip = ApiConstants.defaultPageSkip;
  int _total = 0;
  bool _hasMore = true;
  bool _fetching = false;
  bool _loadingMore = false;
  bool _isSubmitting = false;
  bool _loadingCategories = false;
  bool _categoriesLoaded = false;
  String? _loadMoreError;
  String? _categoriesError;
  bool _disposed = false;

  ProductStatus get status => _status;
  List<Product> get products => _products;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;
  int get total => _total;
  bool get hasMore => _hasMore;
  bool get isLoading => _status == ProductStatus.loading;
  bool get isFetching => _fetching;
  bool get isLoadingMore => _loadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get isLoadingCategories => _loadingCategories;
  String? get loadMoreError => _loadMoreError;
  String? get categoriesError => _categoriesError;

  List<String> get categories {
    final seen = <String>{};
    final merged = <String>[];
    for (final category in _apiCategories) {
      if (category.isNotEmpty && seen.add(category)) {
        merged.add(category);
      }
    }
    for (final product in _products) {
      final category = product.category.trim();
      if (category.isNotEmpty && seen.add(category)) {
        merged.add(category);
      }
    }
    return List.unmodifiable(merged);
  }

  Future<void> loadCategories({bool force = false}) async {
    if (_loadingCategories || (_categoriesLoaded && !force)) return;

    _loadingCategories = true;
    _categoriesError = null;
    _notify();

    try {
      final result = await _getCategories();
      if (_disposed) return;
      _apiCategories = List.unmodifiable(result);
      _categoriesLoaded = true;
    } on AppException catch (e) {
      if (_disposed) return;
      _categoriesError = e.message;
    } catch (_) {
      if (_disposed) return;
      _categoriesError = 'Unable to load categories.';
    } finally {
      _loadingCategories = false;
      _notify();
    }
  }

  void onSearchChanged(String value) {
    final trimmed = value.trim();
    _searchDebounce?.cancel();
    if (trimmed == _searchQuery && _status != ProductStatus.initial) return;
    _searchDebounce = Timer(searchDebounceDuration, () {
      if (_disposed) return;
      _applySearch(trimmed);
    });
  }

  Future<void> searchNow(String value) {
    _searchDebounce?.cancel();
    return _applySearch(value.trim());
  }

  Future<void> clearSearch() {
    _searchDebounce?.cancel();
    if (_searchQuery.isEmpty) return Future.value();
    _searchQuery = '';
    return loadProducts();
  }

  Future<void> _applySearch(String query) {
    _searchQuery = query;
    return loadProducts();
  }

  Future<void> loadProducts({bool refresh = false}) async {
    _searchDebounce?.cancel();
    final seq = ++_requestSeq;
    final query = _searchQuery;

    _fetching = true;
    _loadingMore = false;
    _loadMoreError = null;
    if (!refresh || _products.isEmpty) {
      _status = ProductStatus.loading;
      _errorMessage = '';
      _notify();
    }

    try {
      final page = query.isEmpty
          ? await _getProducts(
              limit: pageSize,
              skip: ApiConstants.defaultPageSkip,
            )
          : await _searchProducts(
              query,
              limit: pageSize,
              skip: ApiConstants.defaultPageSkip,
            );
      if (_disposed || seq != _requestSeq) return;

      _products = List.unmodifiable(page.items);
      _skip = page.items.length;
      _total = page.total;
      _hasMore = page.hasMore;
      _errorMessage = '';
      _status = _products.isEmpty ? ProductStatus.empty : ProductStatus.loaded;
    } on AppException catch (e) {
      if (_disposed || seq != _requestSeq) return;
      _errorMessage = e.message;
      _status = ProductStatus.error;
    } catch (_) {
      if (_disposed || seq != _requestSeq) return;
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _status = ProductStatus.error;
    } finally {
      if (!_disposed && seq == _requestSeq) {
        _fetching = false;
        _notify();
      }
    }
  }

  Future<void> loadMore() async {
    if (_fetching ||
        _loadingMore ||
        !_hasMore ||
        _status != ProductStatus.loaded) {
      return;
    }

    final seq = _requestSeq;
    final query = _searchQuery;

    _loadingMore = true;
    _loadMoreError = null;
    _notify();

    try {
      final page = query.isEmpty
          ? await _getProducts(limit: pageSize, skip: _skip)
          : await _searchProducts(query, limit: pageSize, skip: _skip);
      if (_disposed || seq != _requestSeq) return;

      _products = List.unmodifiable([..._products, ...page.items]);
      _skip += page.items.length;
      _total = page.total;
      _hasMore = page.items.isNotEmpty && _skip < _total;
    } on AppException catch (e) {
      if (_disposed || seq != _requestSeq) return;
      _loadMoreError = e.message;
    } catch (_) {
      if (_disposed || seq != _requestSeq) return;
      _loadMoreError = 'Unable to load more products. Please try again.';
    } finally {
      if (!_disposed && seq == _requestSeq) {
        _loadingMore = false;
        _notify();
      }
    }
  }

  Future<void> refreshProducts() => loadProducts(refresh: true);

  Future<Product> addProduct({
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) async {
    _isSubmitting = true;
    _notify();

    try {
      final created = await _addProduct(
        title: title,
        price: price,
        category: category,
        description: description,
        stock: stock,
        image: image,
      );
      if (_disposed) return created;

      var uniqueId = created.id;
      if (uniqueId <= 0 || _products.any((p) => p.id == uniqueId)) {
        final maxId = _products.fold<int>(
          0,
          (max, item) => item.id > max ? item.id : max,
        );
        uniqueId = maxId + 1;
      }

      final localProduct = created.copyWith(
        id: uniqueId,
        isLocalOnly: true,
        localImageBytes: image?.bytes ?? created.localImageBytes,
      );

      _products = List.unmodifiable([localProduct, ..._products]);
      _total += 1;
      _skip += 1;
      _status = ProductStatus.loaded;
      return localProduct;
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  Future<Product> updateProduct(
    Product existing, {
    required String title,
    required double price,
    required String category,
    String description = '',
    int stock = 0,
    ProductImageFile? image,
  }) async {
    _isSubmitting = true;
    _notify();

    try {
      final Product merged;
      if (existing.isLocalOnly) {
        merged = existing.copyWith(
          title: title,
          price: price,
          category: category,
          description: description,
          stock: stock,
          localImageBytes: image?.bytes ?? existing.localImageBytes,
        );
      } else {
        final updated = await _updateProduct(
          existing.id,
          title: title,
          price: price,
          category: category,
          description: description,
          stock: stock,
          image: image,
        );

        merged = updated.copyWith(
          thumbnail: image == null && updated.thumbnail.isEmpty
              ? existing.thumbnail
              : updated.thumbnail,
          localImageBytes: image?.bytes ?? existing.localImageBytes,
          rating: updated.rating == 0.0 ? existing.rating : updated.rating,
        );
      }

      if (_disposed) return merged;

      _products = List.unmodifiable(
        _products.map((item) => item.id == existing.id ? merged : item),
      );
      return merged;
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  Future<void> deleteProduct(int id) async {
    _isSubmitting = true;
    _notify();

    try {
      final target = _products.where((item) => item.id == id).firstOrNull;
      if (target == null || !target.isLocalOnly) {
        await _deleteProduct(id);
      }
      if (_disposed) return;

      final beforeCount = _products.length;
      final remaining = _products.where((item) => item.id != id).toList();
      final removedCount = beforeCount - remaining.length;

      _products = List.unmodifiable(remaining);
      if (removedCount > 0) {
        _total = (_total - removedCount).clamp(0, _total);
        _skip = (_skip - removedCount).clamp(0, _skip);
      }
      _status = _products.isEmpty ? ProductStatus.empty : ProductStatus.loaded;
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _disposed = true;
    super.dispose();
  }
}
