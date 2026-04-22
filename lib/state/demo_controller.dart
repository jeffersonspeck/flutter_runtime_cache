import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

enum DemoStatus { idle, loading, success, error, refreshing, empty }

class DemoController extends ChangeNotifier {
  final ProductRepository repository;

  DemoController(this.repository);

  DemoStatus status = DemoStatus.idle;
  List<Product> products = [];
  String? errorMessage;
  String explanation = 'Escolha uma estratégia e carregue os produtos.';
  bool useMemoryCache = true;
  bool useLocalCache = true;
  bool useImageCache = true;
  CacheStrategy strategy = CacheStrategy.cacheFirst;
  DataOrigin? lastOrigin;
  bool usedBackgroundRefresh = false;

  void setMemoryCache(bool value) {
    useMemoryCache = value;
    notifyListeners();
  }

  void setLocalCache(bool value) {
    useLocalCache = value;
    notifyListeners();
  }

  void setImageCache(bool value) {
    useImageCache = value;
    notifyListeners();
  }

  void setStrategy(CacheStrategy value) {
    strategy = value;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    status = products.isEmpty ? DemoStatus.loading : DemoStatus.refreshing;
    errorMessage = null;
    explanation = 'Executando a estratégia selecionada...';
    notifyListeners();

    try {
      final result = await repository.getProducts(
        useMemoryCache: useMemoryCache,
        useLocalCache: useLocalCache,
        strategy: strategy,
        onBackgroundRefresh: (updated) {
          products = updated;
          usedBackgroundRefresh = true;
          explanation = 'Os dados foram atualizados em segundo plano.';
          status = updated.isEmpty ? DemoStatus.empty : DemoStatus.success;
          notifyListeners();
        },
      );

      products = result.products;
      lastOrigin = result.origin;
      usedBackgroundRefresh = result.didBackgroundRefresh;
      status = products.isEmpty ? DemoStatus.empty : DemoStatus.success;
      explanation = _buildExplanation();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Falha ao carregar produtos: $e';
      status = DemoStatus.error;
      explanation = 'A tentativa atual falhou. Verifique a estratégia e os caches disponíveis.';
      notifyListeners();
    }
  }

  Future<void> clearCaches() async {
    await repository.clearCaches();
    explanation = 'Cache em memória e cache local foram limpos.';
    notifyListeners();
  }

  String _buildExplanation() {
    final originLabel = switch (lastOrigin) {
      DataOrigin.memoryCache => 'cache em memória',
      DataOrigin.localCache => 'cache local persistente',
      DataOrigin.network => 'rede',
      DataOrigin.networkFallbackToLocal => 'cache local após falha de rede',
      null => 'origem desconhecida',
    };

    final strategyLabel = switch (strategy) {
      CacheStrategy.cacheFirst => 'Cache-First',
      CacheStrategy.networkFirst => 'Network-First',
      CacheStrategy.staleWhileRevalidate => 'Stale-While-Revalidate',
    };

    return 'Estratégia: $strategyLabel. Fonte usada: $originLabel. '
        'Cache em memória: ${useMemoryCache ? 'ativo' : 'desativado'}. '
        'Cache local: ${useLocalCache ? 'ativo' : 'desativado'}. '
        '${usedBackgroundRefresh ? 'Houve atualização em segundo plano.' : 'Sem atualização em background nesta execução.'}';
  }
}
