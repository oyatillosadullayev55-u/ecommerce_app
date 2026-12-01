import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import 'session_list.dart';

class CartProvider extends SessionList<CartItem> {
  CartProvider(this._orders);

  final OrderService _orders;

  double get total => items.fold(0, (sum, item) => sum + item.total);

  @override
  Future<List<CartItem>> fetch() => _orders.cartItems();

  Future<void> add({
    required int productId,
    required int quantity,
    Map<String, String> properties = const {},
  }) async {
    await _orders.addToCart(
      productId: productId,
      quantity: quantity,
      properties: properties,
    );
    await load();
  }

  Future<void> remove(int cartItemId) async {
    await _orders.removeFromCart(cartItemId);
    items = items.where((i) => i.id != cartItemId).toList();
    notifyListeners();
    await load();
  }

  Future<void> checkout(OrderRequest request) async {
    await _orders.createOrder(request);
    await load();
  }
}
