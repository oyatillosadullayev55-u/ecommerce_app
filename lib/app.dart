import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/home_shell.dart';
import 'services/action_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';
import 'services/user_service.dart';

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    final users = UserService(api);
    final actions = ActionService(api);
    final orders = OrderService(api);

    return MultiProvider(
      providers: [
        Provider.value(value: users),
        Provider.value(value: ProductService(api)),
        Provider.value(value: actions),
        Provider.value(value: orders),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api, users)..restore(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          lazy: false,
          create: (_) => CartProvider(orders),
          update: (_, auth, cart) => cart!..syncAuth(auth.isLoggedIn),
        ),
        ChangeNotifierProxyProvider<AuthProvider, WishlistProvider>(
          lazy: false,
          create: (_) => WishlistProvider(actions),
          update: (_, auth, wishlist) => wishlist!..syncAuth(auth.isLoggedIn),
        ),
      ],
      child: MaterialApp(
        title: 'E-Commerce',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: const HomeShell(),
      ),
    );
  }

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF5B4BDB),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
  );
}
