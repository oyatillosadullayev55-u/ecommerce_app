import '../core/json.dart';

class Review {
  const Review({required this.stars, this.comment = '', this.createdAt});

  final int stars;
  final String comment;
  final DateTime? createdAt;

  factory Review.fromJson(Json json) => Review(
    stars: asInt(json['stars']),
    comment: asString(json['comment']),
    createdAt: asDate(json['created_at']),
  );
}
