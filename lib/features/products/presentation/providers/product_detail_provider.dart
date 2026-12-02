import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_by_id.dart';
import 'product_provider.dart';

enum ProductDetailStatus {
  initial,
  loading,
  loaded,
  error,
}

class ProductDetailProvider extends ChangeNotifier {
  ProductDetailProvider({required this._getProductById});

  final GetProductById _getProductById;

  ProductDetailStatus _status = ProductDetailStatus.initial;
  Product? _product;
  String _errorMessage = '';
  bool _deleting = false;
  bool _disposed = false;

  ProductDetailStatus get status => _status;
  Product? get product => _product;
  String get errorMessage => _errorMessage;
  bool get isDeleting => _deleting;

  Future<void> loadDetail(int id, {Product? initialProduct}) async {
    if (initialProduct != null && initialProduct.isLocalOnly) {
      _product = initialProduct;
      _errorMessage = '';
      _status = ProductDetailStatus.loaded;
      _notify();
      return;
    }

    _status = ProductDetailStatus.loading;
    _errorMessage = '';
    _notify();

    try {
      final result = await _getProductById(id);
      if (_disposed) return;

      _product = result;
      _status = ProductDetailStatus.loaded;
    } on ServerException catch (e) {
      if (_disposed) return;
      if (e.statusCode == 404 && initialProduct != null) {
        _product = initialProduct;
        _status = ProductDetailStatus.loaded;
      } else {
        _errorMessage = e.message;
        _status = ProductDetailStatus.error;
      }
    } on AppException catch (e) {
      if (_disposed) return;
      _errorMessage = e.message;
      _status = ProductDetailStatus.error;
    } catch (_) {
      if (_disposed) return;
      _errorMessage = 'Unable to load product details. Please try again.';
      _status = ProductDetailStatus.error;
    } finally {
      _notify();
    }
  }

  void applyUpdatedProduct(Product updated) {
    _product = updated;
    _status = ProductDetailStatus.loaded;
    _notify();
  }

  Future<void> deleteCurrent(ProductProvider listProvider) async {
    final target = _product;
    if (target == null || _deleting) return;

    _deleting = true;
    _notify();

    try {
      await listProvider.deleteProduct(target.id);
    } finally {
      _deleting = false;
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
    _disposed = true;
    super.dispose();
  }
}
