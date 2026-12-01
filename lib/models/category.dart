import '../core/config.dart';
import '../core/json.dart';

class Category {
  const Category({required this.id, required this.title, this.imageUrl});

  final int id;
  final String title;
  final String? imageUrl;

  factory Category.fromJson(Json json) => Category(
    id: asInt(json['id']),
    title: asString(json['title']),
    imageUrl: AppConfig.resolveUrl(json['image'] as String?),
  );
}
