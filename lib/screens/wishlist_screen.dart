import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common.dart';
import '../widgets/login_prompt.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AuthProvider, bool>((a) => a.isLoggedIn);
    final wishlist = context.watch<WishlistProvider>();

    Widget body;
    if (!loggedIn) {
      body = const LoginPrompt(
        message: 'Istaklar ro\'yxatini ko\'rish uchun tizimga kiring',
      );
    } else if (wishlist.loading && wishlist.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (wishlist.error != null && wishlist.items.isEmpty) {
      body = MessageView(
        icon: Icons.cloud_off,
        message: wishlist.error!,
        onAction: wishlist.load,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: wishlist.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (wishlist.items.isEmpty)
              const SliverFillRemaining(
                child: MessageView(
                  icon: Icons.favorite_border,
                  message: 'Istaklar ro\'yxati bo\'sh',
                ),
              )
            else
              ProductGrid(wishlist.items),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Istaklar')),
      body: body,
    );
  }
}
