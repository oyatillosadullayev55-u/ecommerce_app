import '../core/json.dart';
import 'product.dart';

class ProductDetail {
  const ProductDetail({
    required this.product,
    required this.description,
    required this.quantity,
    required this.properties,
  });

  final Product product;
  final String description;

  /// Omborda qolgan soni.
  final int quantity;

  /// Tanlanadigan xususiyatlar: `{"size": ["L", "XL"]}`.
  final Map<String, List<String>> properties;

  factory ProductDetail.fromJson(Json json) {
    final raw = asMap(json['properties']) ?? const {};
    return ProductDetail(
      product: Product.fromJson(json),
      description: asString(json['description']),
      quantity: asInt(json['quantity']),
      properties: {
        for (final e in raw.entries)
          if (e.value is List && (e.value as List).isNotEmpty)
            e.key: (e.value as List).map((v) => '$v').toList(),
      },
    );
  }
}
