import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final bool useImageCache;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.useImageCache,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 1.4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: useImageCache
                  ? CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 40),
                    )
                  : Image.network(
                      product.thumbnail,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Categoria: ${product.category}'),
          const SizedBox(height: 4),
          Text('Preço: US\$ ${product.price.toStringAsFixed(2)}'),
          const SizedBox(height: 4),
          Text('Avaliação: ${product.rating.toStringAsFixed(1)}'),
          const SizedBox(height: 16),
          Text(product.description),
        ],
      ),
    );
  }
}
