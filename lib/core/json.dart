/// JSON qiymatlarini xavfsiz o'qish uchun yordamchilar.
typedef Json = Map<String, dynamic>;

int asInt(Object? v, [int fallback = 0]) {
  if (v is num) return v.toInt();
  if (v is String) return num.tryParse(v)?.toInt() ?? fallback;
  return fallback;
}

double asDouble(Object? v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

String asString(Object? v, [String fallback = '']) =>
    v == null ? fallback : v.toString();

DateTime? asDate(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

Json? asMap(Object? v) => v is Map ? Json.from(v) : null;

/// Javob oddiy ro'yxat yoki `{"results": [...]}` ko'rinishida bo'lishi mumkin.
List<Object?> asList(Object? v, [List<String> keys = const []]) {
  if (v is List) return v;
  if (v is Map) {
    for (final key in [...keys, 'results', 'data', 'items']) {
      final inner = v[key];
      if (inner is List) return inner;
    }
  }
  return const [];
}

List<Json> asMapList(Object? v, [List<String> keys = const []]) =>
    asList(v, keys).whereType<Map>().map(Json.from).toList();

/// `{"color": "black"}` yoki `[{"key": "color", "value": "black"}]`.
Map<String, String> asProperties(Object? v) {
  if (v is Map) {
    return {for (final e in v.entries) '${e.key}': asString(e.value)};
  }
  if (v is List) {
    return {
      for (final item in v.whereType<Map>())
        asString(item['key']): asString(item['value']),
    };
  }
  return const {};
}
