import '../core/config.dart';
import '../core/json.dart';
import 'category.dart';

/// Ro'yxat, istaklar, savat va buyurtmalarda keladigan mahsulot.
class Product {
  const Product({
    required this.id,
    required this.title,
    this.price = 0,
    this.discountPrice,
    this.discountPercent,
    this.stars = 0,
    this.reviewQuantity = 0,
    this.category,
    this.pictures = const [],
  });

  final int id;
  final String title;
  final double price;
  final double? discountPrice;
  final int? discountPercent;
  final double stars;
  final int reviewQuantity;

  /// Ba'zi javoblarda kategoriya faqat ID bo'lib keladi, unda `null`.
  final Category? category;
  final List<String> pictures;

  String? get mainPicture => pictures.isEmpty ? null : pictures.first;

  bool get hasDiscount {
    final d = discountPrice;
    return d != null && d > 0 && d < price;
  }

  /// Xaridor to'laydigan narx.
  double get finalPrice => hasDiscount ? discountPrice! : price;

  factory Product.fromJson(Json json) {
    final category = asMap(json['category']);
    return Product(
      id: asInt(json['id']),
      title: asString(json['title']),
      price: asDouble(json['price']),
      discountPrice: json['discount_price'] == null
          ? null
          : asDouble(json['discount_price']),
      discountPercent: json['discount_percent'] == null
          ? null
          : asInt(json['discount_percent']),
      stars: asDouble(json['stars']),
      reviewQuantity: asInt(json['review_quantity']),
      category: category == null ? null : Category.fromJson(category),
      pictures: parsePictures(json['pictures']),
    );
  }

  /// Rasmlar ro'yxatda `["/media/a.jpg"]`, batafsil sahifada esa
  /// `[{"file": "/media/a.jpg", "as_main": false}]` ko'rinishida keladi.
  static List<String> parsePictures(Object? raw) {
    if (raw is! List) return const [];
    final main = <String>[];
    final others = <String>[];
    for (final item in raw) {
      final path = item is Map ? item['file'] : item;
      final url = AppConfig.resolveUrl(path is String ? path : null);
      if (url == null) continue;
      (item is Map && item['as_main'] == true ? main : others).add(url);
    }
    return [...main, ...others];
  }
}
