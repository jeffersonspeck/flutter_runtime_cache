import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/demo_controller.dart';
import 'product_detail_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DemoController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Catálogo demonstrativo'),
            actions: [
              IconButton(
                onPressed: controller.loadProducts,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: switch (controller.status) {
            DemoStatus.loading => const Center(child: CircularProgressIndicator()),
            DemoStatus.error => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(controller.errorMessage ?? 'Erro desconhecido'),
                ),
              ),
            DemoStatus.empty => const Center(child: Text('Sem dados para exibir.')),
            _ => Column(
                children: [
                  if (controller.status == DemoStatus.refreshing)
                    const LinearProgressIndicator(minHeight: 3),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(controller.explanation),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: controller.products.length,
                      itemBuilder: (context, index) {
                        final product = controller.products[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 56,
                              height: 56,
                              child: controller.useImageCache
                                  ? CachedNetworkImage(
                                      imageUrl: product.thumbnail,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Center(
                                        child: SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                                    )
                                  : Image.network(
                                      product.thumbnail,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                    ),
                            ),
                          ),
                          title: Text(product.title),
                          subtitle: Text('US\$ ${product.price.toStringAsFixed(2)} • ${product.category}'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailPage(
                                  product: product,
                                  useImageCache: controller.useImageCache,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
          },
        );
      },
    );
  }
}
