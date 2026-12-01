import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../screens/product_detail_screen.dart';
import 'common.dart';

class WishlistButton extends StatelessWidget {
  const WishlistButton(this.product, {super.key});

  final Product product;

  Future<void> _toggle(BuildContext context) async {
    final wasGuest = !context.read<AuthProvider>().isLoggedIn;
    if (!await requireLogin(context) || !context.mounted) return;
    final wishlist = context.read<WishlistProvider>();
    await runAction(context, () async {
      if (wasGuest) {
        // Avval serverdagi ro'yxatni olamiz, saqlanganini o'chirib yubormaslik
        // uchun.
        await wishlist.load();
        if (wishlist.contains(product.id)) return;
      }
      await wishlist.toggle(product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.select<WishlistProvider, bool>(
      (w) => w.contains(product.id),
    );
    return IconButton.filledTonal(
      tooltip: saved ? 'Istaklardan o\'chirish' : 'Istaklarga qo\'shish',
      onPressed: () => _toggle(context),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        color: saved ? Colors.red : null,
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = product.hasDiscount
        ? ((1 - product.finalPrice / product.price) * 100).round()
        : 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: product.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkPicture(product.mainPicture),
                  if (percent > 0)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Badge(label: Text('-$percent%')),
                    ),
                  Positioned(right: 4, top: 4, child: WishlistButton(product)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(
                        ' ${product.stars.toStringAsFixed(1)} '
                        '(${product.reviewQuantity})',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  PriceText(product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.products, {super.key});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    // Tizimda shrift kattalashtirilsa, karta balandligi ham o'sadi.
    final textHeight = MediaQuery.textScalerOf(context).scale(130);
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          const spacing = 12.0;
          final columns = (constraints.crossAxisExtent / 220).ceil().clamp(
            2,
            8,
          );
          final width =
              (constraints.crossAxisExtent - spacing * (columns - 1)) / columns;
          return SliverGrid.builder(
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              mainAxisExtent: width + textHeight,
            ),
            itemBuilder: (_, i) =>
                ProductCard(products[i], key: ValueKey(products[i].id)),
          );
        },
      ),
    );
  }
}
