import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/product_repository.dart';
import '../state/demo_controller.dart';
import '../widgets/explanation_card.dart';
import 'catalog_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DemoController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Demo de Cache, Latência e Responsividade'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const ExplanationCard(
                title: 'O que este projeto demonstra',
                body:
                    'Este app implementa cache em memória, cache local persistente, cache de imagens, '
                    'estados explícitos de tela e três estratégias de obtenção de dados. A tela permite '
                    'ligar e desligar os mecanismos para observar o comportamento da aplicação.',
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Configurações da demonstração', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<CacheStrategy>(
                        value: controller.strategy,
                        decoration: const InputDecoration(
                          labelText: 'Estratégia de carregamento',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: CacheStrategy.cacheFirst,
                            child: Text('Cache-First'),
                          ),
                          DropdownMenuItem(
                            value: CacheStrategy.networkFirst,
                            child: Text('Network-First'),
                          ),
                          DropdownMenuItem(
                            value: CacheStrategy.staleWhileRevalidate,
                            child: Text('Stale-While-Revalidate'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) controller.setStrategy(value);
                        },
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ativar cache em memória'),
                        subtitle: const Text('Reaproveita dados durante a execução atual do app.'),
                        value: controller.useMemoryCache,
                        onChanged: controller.setMemoryCache,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ativar cache local persistente'),
                        subtitle: const Text('Mantém dados entre sessões usando armazenamento local.'),
                        value: controller.useLocalCache,
                        onChanged: controller.setLocalCache,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ativar cache de imagens'),
                        subtitle: const Text('Alterna entre CachedNetworkImage e Image.network.'),
                        value: controller.useImageCache,
                        onChanged: controller.setImageCache,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ações', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          ElevatedButton.icon(
                            onPressed: controller.loadProducts,
                            icon: const Icon(Icons.cloud_download),
                            label: const Text('Carregar produtos'),
                          ),
                          ElevatedButton.icon(
                            onPressed: controller.clearCaches,
                            icon: const Icon(Icons.cleaning_services),
                            label: const Text('Limpar caches'),
                          ),
                          ElevatedButton.icon(
                            onPressed: controller.products.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const CatalogPage()),
                                    );
                                  },
                            icon: const Icon(Icons.storefront),
                            label: const Text('Abrir catálogo'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ExplanationCard(
                title: 'Estado atual',
                body: controller.explanation,
              ),
              const SizedBox(height: 12),
              ExplanationCard(
                title: 'Como observar o comportamento',
                body:
                    '1) Carregue os produtos com Cache-First e caches ativos.\n'
                    '2) Navegue para o catálogo e volte.\n'
                    '3) Desative o cache em memória e repita.\n'
                    '4) Ative Stale-While-Revalidate para ver atualização em segundo plano.\n'
                    '5) Desative o cache de imagens para comparar a percepção visual.',
              ),
            ],
          ),
        );
      },
    );
  }
}
