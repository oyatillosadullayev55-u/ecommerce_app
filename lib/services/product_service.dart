import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../core/json.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/product_detail.dart';

/// `/product/...` endpointlari.
class ProductService {
  const ProductService(this._api);

  final ApiClient _api;

  /// GET /product/categories/
  Future<List<Category>> categories() async {
    final data = await _api.get('/product/categories/');
    return asMapList(data).map(Category.fromJson).toList();
  }

  /// GET /product/list/?category_id=
  Future<List<Product>> products({int? categoryId}) async {
    final data = await _api.get(
      '/product/list/',
      query: {'category_id': ?categoryId},
    );
    return asMapList(data).map(Product.fromJson).toList();
  }

  /// GET /product/detail/?product_id=
  Future<ProductDetail> detail(int productId) async {
    final data = await _api.get(
      '/product/detail/',
      query: {'product_id': productId},
    );
    // Swagger ro'yxat deydi, server esa bitta obyekt qaytaradi.
    final map = data is List ? asMapList(data).firstOrNull : asMap(data);
    if (map == null) throw const ApiException('Mahsulot topilmadi.');
    return ProductDetail.fromJson(map);
  }
}
