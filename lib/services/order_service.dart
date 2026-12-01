import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../core/json.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

/// `/order/...` endpointlari: savat va buyurtmalar.
class OrderService {
  const OrderService(this._api);

  final ApiClient _api;

  /// GET /order/cart-items/
  Future<List<CartItem>> cartItems() async {
    final data = await _api.get('/order/cart-items/');
    return asMapList(data, [
      'cart_items',
      'cart',
    ]).map(CartItem.fromJson).toList();
  }

  /// POST /order/add-to-cart/
  Future<void> addToCart({
    required int productId,
    required int quantity,
    Map<String, String> properties = const {},
  }) => _api.post(
    '/order/add-to-cart/',
    body: {
      'product_id': productId,
      'quantity': quantity,
      // Swagger "required" ro'yxatida `count` yozilgan, sxemada esa
      // `quantity`. Ikkalasini yuboramiz.
      'count': quantity,
      'properties': properties,
    },
  );

  /// DELETE /order/remove-from-cart?cart_item_id= (oxirida "/" yo'q)
  Future<void> removeFromCart(int cartItemId) => _api.delete(
    '/order/remove-from-cart',
    query: {'cart_item_id': cartItemId},
  );

  /// POST /order/create/
  Future<void> createOrder(OrderRequest request) =>
      _api.post('/order/create/', body: request.toJson());

  /// GET /order/list/
  Future<List<OrderSummary>> orders() async {
    final data = await _api.get('/order/list/');
    return asMapList(data, ['orders']).map(OrderSummary.fromJson).toList();
  }

  /// GET /order/detail/?order_id=
  Future<OrderDetails> orderDetail(int orderId) async {
    final data = await _api.get('/order/detail/', query: {'order_id': orderId});
    final map = data is List ? asMapList(data).firstOrNull : asMap(data);
    if (map == null) throw const ApiException('Buyurtma topilmadi.');
    return OrderDetails.fromJson(map);
  }
}
