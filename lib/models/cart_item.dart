import '../core/json.dart';
import 'product.dart';

class CartItem {
  const CartItem({
    required this.id,
    required this.product,
    required this.quantity,
    this.properties = const {},
  });

  /// Savatdagi qator ID si (o'chirish va buyurtma berishda ishlatiladi).
  final int id;
  final Product product;
  final int quantity;
  final Map<String, String> properties;

  double get total => product.finalPrice * quantity;

  /// Swagger'da bu javob sxemasi ko'rsatilmagan, shuning uchun mahsulot
  /// obyekt, ID yoki "tekis" maydonlar bo'lib kelishi hisobga olingan.
  factory CartItem.fromJson(Json json) {
    final raw = json['product'];
    final map = asMap(raw);
    final productId = raw ?? json['product_id'];
    final product = map != null
        ? Product.fromJson(map)
        : Product.fromJson({
            ...json,
            'id': productId,
            'title':
                json['product_title'] ??
                json['title'] ??
                'Mahsulot #$productId',
          });
    return CartItem(
      id: asInt(json['id'] ?? json['cart_item_id']),
      product: product,
      quantity: asInt(json['quantity'] ?? json['count'], 1),
      properties: asProperties(json['properties']),
    );
  }
}
