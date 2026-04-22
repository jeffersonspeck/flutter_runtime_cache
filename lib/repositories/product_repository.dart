import '../cache/product_local_cache.dart';
import '../cache/product_memory_cache.dart';
import '../models/product.dart';
import '../services/product_api.dart';

enum CacheStrategy { cacheFirst, networkFirst, staleWhileRevalidate }

enum DataOrigin { memoryCache, localCache, network, networkFallbackToLocal }

class ProductFetchResult {
  final List<Product> products;
  final DataOrigin origin;
  final bool didBackgroundRefresh;

  const ProductFetchResult({
    required this.products,
    required this.origin,
    this.didBackgroundRefresh = false,
  });
}

class ProductRepository {
  final ProductApi api;
  final ProductMemoryCache memoryCache;
  final ProductLocalCache localCache;

  ProductRepository({
    required this.api,
    required this.memoryCache,
    required this.localCache,
  });

  Duration ttl = const Duration(minutes: 5);

  Future<ProductFetchResult> getProducts({
    required bool useMemoryCache,
    required bool useLocalCache,
    required CacheStrategy strategy,
    void Function(List<Product>)? onBackgroundRefresh,
  }) async {
    switch (strategy) {
      case CacheStrategy.cacheFirst:
        return _cacheFirst(
          useMemoryCache: useMemoryCache,
          useLocalCache: useLocalCache,
        );
      case CacheStrategy.networkFirst:
        return _networkFirst(
          useMemoryCache: useMemoryCache,
          useLocalCache: useLocalCache,
        );
      case CacheStrategy.staleWhileRevalidate:
        return _staleWhileRevalidate(
          useMemoryCache: useMemoryCache,
          useLocalCache: useLocalCache,
          onBackgroundRefresh: onBackgroundRefresh,
        );
    }
  }

  Future<ProductFetchResult> _cacheFirst({
    required bool useMemoryCache,
    required bool useLocalCache,
  }) async {
    if (useMemoryCache) {
      final memoryData = memoryCache.getIfValid(ttl);
      if (memoryData != null) {
        return ProductFetchResult(
          products: memoryData,
          origin: DataOrigin.memoryCache,
        );
      }
    }

    if (useLocalCache) {
      final localData = await localCache.getProducts();
      final localCachedAt = localCache.getCachedAt();
      final localIsValid = localCachedAt != null && DateTime.now().difference(localCachedAt) < ttl;
      if (localData.isNotEmpty && localIsValid) {
        if (useMemoryCache) memoryCache.save(localData);
        return ProductFetchResult(
          products: localData,
          origin: DataOrigin.localCache,
        );
      }
    }

    final remoteData = await api.fetchProducts();
    if (useMemoryCache) memoryCache.save(remoteData);
    if (useLocalCache) await localCache.save(remoteData);
    return ProductFetchResult(products: remoteData, origin: DataOrigin.network);
  }

  Future<ProductFetchResult> _networkFirst({
    required bool useMemoryCache,
    required bool useLocalCache,
  }) async {
    try {
      final remoteData = await api.fetchProducts();
      if (useMemoryCache) memoryCache.save(remoteData);
      if (useLocalCache) await localCache.save(remoteData);
      return ProductFetchResult(products: remoteData, origin: DataOrigin.network);
    } catch (_) {
      if (useMemoryCache) {
        final memoryData = memoryCache.getIfValid(ttl);
        if (memoryData != null) {
          return ProductFetchResult(
            products: memoryData,
            origin: DataOrigin.memoryCache,
          );
        }
      }

      if (useLocalCache) {
        final localData = await localCache.getProducts();
        if (localData.isNotEmpty) {
          return ProductFetchResult(
            products: localData,
            origin: DataOrigin.networkFallbackToLocal,
          );
        }
      }
      rethrow;
    }
  }

  Future<ProductFetchResult> _staleWhileRevalidate({
    required bool useMemoryCache,
    required bool useLocalCache,
    void Function(List<Product>)? onBackgroundRefresh,
  }) async {
    if (useMemoryCache) {
      final memoryData = memoryCache.getIfValid(ttl);
      if (memoryData != null) {
        _refreshInBackground(
          useMemoryCache: useMemoryCache,
          useLocalCache: useLocalCache,
          onBackgroundRefresh: onBackgroundRefresh,
        );
        return ProductFetchResult(
          products: memoryData,
          origin: DataOrigin.memoryCache,
          didBackgroundRefresh: true,
        );
      }
    }

    if (useLocalCache) {
      final localData = await localCache.getProducts();
      if (localData.isNotEmpty) {
        if (useMemoryCache) memoryCache.save(localData);
        _refreshInBackground(
          useMemoryCache: useMemoryCache,
          useLocalCache: useLocalCache,
          onBackgroundRefresh: onBackgroundRefresh,
        );
        return ProductFetchResult(
          products: localData,
          origin: DataOrigin.localCache,
          didBackgroundRefresh: true,
        );
      }
    }

    final remoteData = await api.fetchProducts();
    if (useMemoryCache) memoryCache.save(remoteData);
    if (useLocalCache) await localCache.save(remoteData);
    return ProductFetchResult(products: remoteData, origin: DataOrigin.network);
  }

  void _refreshInBackground({
    required bool useMemoryCache,
    required bool useLocalCache,
    void Function(List<Product>)? onBackgroundRefresh,
  }) {
    Future(() async {
      try {
        final remoteData = await api.fetchProducts();
        if (useMemoryCache) memoryCache.save(remoteData);
        if (useLocalCache) await localCache.save(remoteData);
        onBackgroundRefresh?.call(remoteData);
      } catch (_) {
        // Ignora erro em background para manter a continuidade visual.
      }
    });
  }

  Future<void> clearCaches() async {
    memoryCache.clear();
    await localCache.clear();
  }
}
