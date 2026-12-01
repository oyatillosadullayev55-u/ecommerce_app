import '../core/api_client.dart';
import '../core/json.dart';
import '../models/product.dart';
import '../models/review.dart';

/// `/action/...` endpointlari: istaklar va sharhlar.
class ActionService {
  const ActionService(this._api);

  final ApiClient _api;

  /// GET /action/my-wishlist/
  Future<List<Product>> wishlist() async {
    final data = await _api.get('/action/my-wishlist/');
    return parseWishlist(data);
  }

  /// Element mahsulotning o'zi yoki `{user, product}` bo'lishi mumkin.
  static List<Product> parseWishlist(Object? data) {
    return asMapList(data, ['wishlist', 'products']).map((item) {
      final product = item['product'];
      if (product is Map) return Product.fromJson(Json.from(product));
      if (product is num) {
        return Product(id: product.toInt(), title: 'Mahsulot #$product');
      }
      return Product.fromJson(item);
    }).toList();
  }

  /// POST /action/add-to-wishlist/?product_id=
  Future<void> addToWishlist(int productId) =>
      _api.post('/action/add-to-wishlist/', query: {'product_id': productId});

  /// DELETE /action/remove-from-wishlist/?product_id=
  Future<void> removeFromWishlist(int productId) => _api.delete(
    '/action/remove-from-wishlist/',
    query: {'product_id': productId},
  );

  /// GET /action/product-reviews/?product_id=
  Future<List<Review>> reviews(int productId) async {
    final data = await _api.get(
      '/action/product-reviews/',
      query: {'product_id': productId},
    );
    return asMapList(data).map(Review.fromJson).toList();
  }

  /// POST /action/submit-review/
  Future<void> submitReview({
    required int productId,
    required int stars,
    required String comment,
  }) => _api.post(
    '/action/submit-review/',
    body: {'product': productId, 'stars': stars, 'comment': comment},
  );
}
