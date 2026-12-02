/// Konstanta konfigurasi API yang digunakan bersama oleh layanan jaringan dan fitur.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '/products';
  static const String productSearchEndpoint = '/products/search';
  static const String addProductEndpoint = '/products/add';
  static const String categoryListEndpoint = '/products/category-list';
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const int defaultPageLimit = 10;
  static const int defaultPageSkip = 0;
}
