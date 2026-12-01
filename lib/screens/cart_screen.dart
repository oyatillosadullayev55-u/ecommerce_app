import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/cart_item.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/common.dart';
import '../widgets/login_prompt.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AuthProvider, bool>((a) => a.isLoggedIn);
    final cart = context.watch<CartProvider>();

    Widget body;
    if (!loggedIn) {
      body = const LoginPrompt(
        message: 'Savatni ko\'rish uchun tizimga kiring',
      );
    } else if (cart.loading && cart.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (cart.error != null && cart.items.isEmpty) {
      body = MessageView(
        icon: Icons.cloud_off,
        message: cart.error!,
        onAction: cart.load,
      );
    } else if (cart.items.isEmpty) {
      body = MessageView(
        icon: Icons.shopping_cart_outlined,
        message: 'Savat bo\'sh',
        actionLabel: 'Yangilash',
        onAction: cart.load,
      );
    } else {
      body = Column(
        children: [
          if (cart.loading) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: cart.load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: cart.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) =>
                    _CartTile(cart.items[i], key: ValueKey(cart.items[i].id)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 12,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Jami:'),
                    Text(
                      formatPrice(cart.total),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                SubmitButton(
                  busy: false,
                  label: 'Buyurtma berish',
                  onPressed: cart.loading
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Savat')),
      body: body,
    );
  }
}

class _CartTile extends StatefulWidget {
  const _CartTile(this.item, {super.key});

  final CartItem item;

  @override
  State<_CartTile> createState() => _CartTileState();
}

class _CartTileState extends State<_CartTile> {
  bool _removing = false;

  Future<void> _remove() async {
    final yes = await confirm(
      context,
      title: 'Mahsulot savatdan o\'chirilsinmi?',
      action: 'O\'chirish',
    );
    if (!yes || !mounted) return;
    final cart = context.read<CartProvider>();
    setState(() => _removing = true);
    await runAction(context, () => cart.remove(widget.item.id));
    if (mounted) setState(() => _removing = false);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final options = item.properties.values.join(', ');
    return ListTile(
      onTap: item.product.id == 0
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(productId: item.product.id),
              ),
            ),
      leading: SizedBox.square(
        dimension: 56,
        child: NetworkPicture(item.product.mainPicture),
      ),
      title: Text(
        item.product.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          '${item.quantity} × ${formatPrice(item.product.finalPrice)}',
          if (options.isNotEmpty) options,
        ].join('\n'),
      ),
      trailing: IconButton(
        tooltip: 'O\'chirish',
        onPressed: _removing ? null : _remove,
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }
}
