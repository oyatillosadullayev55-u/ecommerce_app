import '../models/product.dart';
import '../services/action_service.dart';
import 'session_list.dart';

class WishlistProvider extends SessionList<Product> {
  WishlistProvider(this._actions);

  final ActionService _actions;
  final Set<int> _busy = {};

  bool contains(int productId) => items.any((p) => p.id == productId);

  @override
  Future<List<Product>> fetch() => _actions.wishlist();

  /// Yurakcha darhol o'zgaradi, server rad etsa qaytariladi.
  Future<void> toggle(Product product) async {
    if (!_busy.add(product.id)) return;
    final current = session;
    final wasSaved = contains(product.id);
    _set(product, saved: !wasSaved);
    try {
      if (wasSaved) {
        await _actions.removeFromWishlist(product.id);
      } else {
        await _actions.addToWishlist(product.id);
      }
    } catch (_) {
      if (current == session) _set(product, saved: wasSaved);
      rethrow;
    } finally {
      _busy.remove(product.id);
    }
    if (current == session) await load();
  }

  void _set(Product product, {required bool saved}) {
    items = [...items.where((p) => p.id != product.id), if (saved) product];
    notifyListeners();
  }
}
