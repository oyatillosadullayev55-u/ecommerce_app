import 'package:ecommerce_app/app.dart';
import 'package:ecommerce_app/core/api_client.dart';
import 'package:ecommerce_app/core/token_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Rasmsiz javoblar: testda rasm keshi pluginlari ishlamaydi.
(int, Object?) _server(String method, String path) => switch (path) {
  '/product/categories/' => (
    200,
    [
      {'id': 1, 'title': 'Kiyim', 'image': null},
    ],
  ),
  '/product/list/' => (
    200,
    [
      {'id': 1, 'title': 'Test shim', 'price': '1000.00'},
    ],
  ),
  '/user/token/' => (200, {'access': 'a', 'refresh': 'r'}),
  '/user/detail/' => (
    200,
    {'id': 1, 'first_name': 'Ali', 'email_or_phone': 'a@b.uz'},
  ),
  '/order/cart-items/' => (
    200,
    [
      {
        'id': 9,
        'quantity': 2,
        'product': {'id': 1, 'title': 'Test shim', 'price': '1000.00'},
      },
    ],
  ),
  '/action/my-wishlist/' => (200, []),
  _ => (404, {'detail': 'yo\'q'}),
};

void main() {
  Future<void> pumpApp(WidgetTester tester, [AuthTokens? tokens]) async {
    final api = ApiClient(
      MemoryTokenStorage(tokens),
      adapter: FakeAdapter((r) => _server(r.method, r.path)),
    );
    await tester.pumpWidget(ShopApp(api: api));
    await tester.pumpAndSettle();
  }

  testWidgets('mehmon katalogni ko\'radi, savat kirishni so\'raydi', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Test shim'), findsOneWidget);
    expect(find.text('Kiyim'), findsOneWidget);

    await tester.tap(find.text('Savat'));
    await tester.pumpAndSettle();

    expect(find.text('Savatni ko\'rish uchun tizimga kiring'), findsOneWidget);
  });

  testWidgets('kirgandan keyin savat va profil yuklanadi', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Kirish'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.uz');
    await tester.enterText(find.byType(TextFormField).at(1), 'test-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Kirish'));
    await tester.pumpAndSettle();

    expect(find.text('Ali'), findsOneWidget);

    await tester.tap(find.text('Savat'));
    await tester.pumpAndSettle();

    expect(find.text("2 000 so'm"), findsOneWidget);
    expect(find.text('Buyurtma berish'), findsOneWidget);
  });
}
