import '../models/product.dart';

class ProductMemoryCache {
  List<Product>? _products;
  DateTime? _cachedAt;

  List<Product>? getIfValid(Duration ttl) {
    if (_products == null || _cachedAt == null) return null;
    final now = DateTime.now();
    final isValid = now.difference(_cachedAt!) < ttl;
    return isValid ? _products : null;
  }

  void save(List<Product> products) {
    _products = products;
    _cachedAt = DateTime.now();
  }

  DateTime? get cachedAt => _cachedAt;

  bool get hasValue => _products != null && _products!.isNotEmpty;

  void clear() {
    _products = null;
    _cachedAt = null;
  }
}
