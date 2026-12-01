import 'package:ecommerce_app/core/api_client.dart';
import 'package:ecommerce_app/core/api_exception.dart';
import 'package:ecommerce_app/core/token_storage.dart';
import 'package:ecommerce_app/models/order.dart';
import 'package:ecommerce_app/services/order_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _old = AuthTokens(access: 'old', refresh: 'r1');

void main() {
  late MemoryTokenStorage storage;

  setUp(() => storage = MemoryTokenStorage(_old));

  Future<ApiClient> client(FakeAdapter adapter) async {
    final api = ApiClient(storage, adapter: adapter);
    await api.restoreSession();
    return api;
  }

  test(
    'eskirgan token bir marta yangilanib, so\'rovlar takrorlanadi',
    () async {
      final adapter = FakeAdapter((r) {
        if (r.path == '/user/token-refresh/') return (200, {'access': 'new'});
        return r.headers['Authorization'] == 'Bearer new'
            ? (200, {'ok': true})
            : (401, {'detail': 'expired'});
      });
      final api = await client(adapter);

      final results = await Future.wait([api.get('/a/'), api.get('/b/')]);

      expect(results, everyElement({'ok': true}));
      expect(adapter.count('/user/token-refresh/'), 1);
      expect(storage.tokens!.access, 'new');
      expect(storage.tokens!.refresh, 'r1');
    },
  );

  test('refresh ham eskirsa sessiya tozalanadi', () async {
    final adapter = FakeAdapter((_) => (401, {'detail': 'expired'}));
    final api = await client(adapter);
    var expired = false;
    api.onSessionExpired = () => expired = true;

    await expectLater(api.get('/a/'), throwsA(isA<ApiException>()));

    expect(expired, isTrue);
    expect(storage.tokens, isNull);
    // Oxirgi qayta urinish tokensiz.
    expect(adapter.authHeaders.last, isNull);
  });

  test('refresh paytida server xatosi sessiyani o\'chirmaydi', () async {
    final adapter = FakeAdapter(
      (r) => r.path == '/user/token-refresh/'
          ? (500, null)
          : (401, {'detail': 'expired'}),
    );
    final api = await client(adapter);

    await expectLater(api.get('/a/'), throwsA(isA<ApiException>()));

    expect(storage.tokens, isNotNull);
  });

  test('login so\'roviga token qo\'shilmaydi', () async {
    final adapter = FakeAdapter((_) => (200, {}));
    final api = await client(adapter);

    await api.post('/user/token/', body: {});

    expect(adapter.authHeaders.single, isNull);
  });

  test('DRF maydon xatolari o\'qiladi', () async {
    final adapter = FakeAdapter(
      (_) => (
        400,
        {
          'password': ['Juda qisqa.'],
        },
      ),
    );
    final api = await client(adapter);

    await expectLater(
      api.post('/x/'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'password: Juda qisqa.',
        ),
      ),
    );
  });

  test('savat va buyurtma so\'rovlari swaggerga mos', () async {
    final adapter = FakeAdapter((_) => (201, {}));
    final orders = OrderService(await client(adapter));

    await orders.removeFromCart(7);
    await orders.createOrder(
      const OrderRequest(
        streetAddress: 's',
        city: 'c',
        phone: '+998901234567',
        email: 'a@b.uz',
        payingAmount: 10,
        paymentType: 'cash',
        cartItemIds: [7],
      ),
    );

    final remove = adapter.requests[0];
    expect(remove.method, 'DELETE');
    expect(remove.uri.path, '/order/remove-from-cart');
    expect(remove.uri.query, 'cart_item_id=7');
    final body = adapter.requests[1].data as Map;
    expect(body['paying_amount'], '10.00');
    expect(body['cart_item_ids'], [7]);
    expect(body.containsKey('coupon_code'), isFalse);
  });
}
