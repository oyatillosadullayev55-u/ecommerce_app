import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_detail.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/review_section.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mahsulot')),
      body: SafeArea(
        child: AsyncView<ProductDetail>(
          load: () => context.read<ProductService>().detail(productId),
          builder: (_, detail, _) => _DetailBody(detail),
        ),
      ),
    );
  }
}

class _DetailBody extends StatefulWidget {
  const _DetailBody(this.detail);

  final ProductDetail detail;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  final Map<String, String> _selected = {};
  int _quantity = 1;
  int _page = 0;
  bool _adding = false;

  static const _labels = {'color': 'Rang', 'size': 'O\'lcham'};

  Future<void> _addToCart() async {
    final detail = widget.detail;
    final missing = detail.properties.keys
        .where((k) => !_selected.containsKey(k))
        .map((k) => _labels[k] ?? k);
    if (missing.isNotEmpty) {
      showMessage(context, 'Tanlang: ${missing.join(', ')}');
      return;
    }
    if (!await requireLogin(context) || !mounted) return;
    setState(() => _adding = true);
    await runAction(
      context,
      () => context.read<CartProvider>().add(
        productId: detail.product.id,
        quantity: _quantity,
        properties: Map.of(_selected),
      ),
      success: 'Savatga qo\'shildi',
    );
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final product = detail.product;
    final theme = Theme.of(context);
    final inStock = detail.quantity > 0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              _gallery(product.pictures),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.title,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  WishlistButton(product),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  Stars(product.stars),
                  Text('${product.reviewQuantity} ta sharh'),
                ],
              ),
              PriceText(product, large: true),
              Text(
                inStock ? 'Omborda: ${detail.quantity} ta' : 'Sotuvda yo\'q',
                style: TextStyle(
                  color: inStock ? null : theme.colorScheme.error,
                ),
              ),
              for (final entry in detail.properties.entries) ...[
                Text(
                  _labels[entry.key] ?? entry.key,
                  style: theme.textTheme.titleSmall,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final value in entry.value)
                      ChoiceChip(
                        label: Text(value),
                        selected: _selected[entry.key] == value,
                        onSelected: (_) =>
                            setState(() => _selected[entry.key] = value),
                      ),
                  ],
                ),
              ],
              if (inStock)
                Row(
                  spacing: 12,
                  children: [
                    IconButton.outlined(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text('$_quantity', style: theme.textTheme.titleMedium),
                    IconButton.outlined(
                      onPressed: _quantity < detail.quantity
                          ? () => setState(() => _quantity++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              SubmitButton(
                busy: _adding,
                label: 'Savatga qo\'shish',
                onPressed: inStock ? _addToCart : null,
              ),
              Text('Tavsif', style: theme.textTheme.titleMedium),
              Text(detail.description),
              const Divider(),
              ReviewSection(productId: product.id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gallery(List<String> pictures) {
    return Column(
      spacing: 8,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: pictures.isEmpty
                ? const NetworkPicture(null)
                : PageView.builder(
                    itemCount: pictures.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) =>
                        NetworkPicture(pictures[i], fit: BoxFit.contain),
                  ),
          ),
        ),
        if (pictures.length > 1) Text('${_page + 1} / ${pictures.length}'),
      ],
    );
  }
}
