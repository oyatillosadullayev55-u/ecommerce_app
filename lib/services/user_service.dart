import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../core/json.dart';
import '../core/token_storage.dart';
import '../models/profile.dart';

/// `/user/...` endpointlari.
class UserService {
  const UserService(this._api);

  final ApiClient _api;

  /// POST /user/register/
  Future<void> register({
    required String firstName,
    required String emailOrPhone,
    required String password,
  }) => _api.post(
    '/user/register/',
    body: {
      'first_name': firstName,
      'email_or_phone': emailOrPhone,
      'password': password,
    },
  );

  /// POST /user/token/
  Future<AuthTokens> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final data = await _api.post(
      '/user/token/',
      body: {'email_or_phone': emailOrPhone, 'password': password},
    );
    return parseTokens(data);
  }

  /// Tokenlar ildizda yoki `data`/`tokens`/`token` ichida kelishi mumkin.
  static AuthTokens parseTokens(Object? data) {
    final root = asMap(data);
    for (final map in [
      root,
      asMap(root?['data']),
      asMap(root?['tokens']),
      asMap(root?['token']),
    ]) {
      final access = asString(map?['access'] ?? map?['access_token']);
      final refresh = asString(map?['refresh'] ?? map?['refresh_token']);
      if (access.isNotEmpty && refresh.isNotEmpty) {
        return AuthTokens(access: access, refresh: refresh);
      }
    }
    throw const ApiException('Server token qaytarmadi.');
  }

  /// GET /user/detail/
  Future<Profile> profile() async {
    final data = await _api.get('/user/detail/');
    return Profile.fromJson(asMap(data) ?? const {});
  }

  /// PUT /user/update-profile/ — barcha maydonlarni yangilash.
  Future<void> replaceProfile(Map<String, String> fields) =>
      _api.put('/user/update-profile/', body: fields);

  /// PATCH /user/update-profile/ — faqat berilgan maydonlarni yangilash.
  Future<void> updateProfile(Map<String, String> fields) =>
      _api.patch('/user/update-profile/', body: fields);
}
