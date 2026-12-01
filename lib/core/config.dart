/// Ilova sozlamalari.
class AppConfig {
  AppConfig._();

  static const String baseUrl = 'https://ecommercev01.pythonanywhere.com';

  /// API rasm manzillarini ba'zan nisbiy ("/media/..."), ba'zan to'liq
  /// qaytaradi. Bu metod ikkalasini ham to'liq manzilga aylantiradi.
  static String? resolveUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    return Uri.parse(baseUrl).resolve(path).toString();
  }
}
