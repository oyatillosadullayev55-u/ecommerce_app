import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'config.dart';
import 'json.dart';
import 'token_storage.dart';

/// Barcha so'rovlar shu klass orqali o'tadi: tokenni qo'shadi, 401 bo'lsa
/// tokenni yangilab so'rovni takrorlaydi.
class ApiClient {
  ApiClient(this._storage, {HttpClientAdapter? adapter})
    : _dio = Dio(_options()),
      _plain = Dio(_options()) {
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
      _plain.httpClientAdapter = adapter;
    }
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  static BaseOptions _options() => BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
    contentType: Headers.jsonContentType,
    headers: {'Accept': 'application/json'},
  );

  /// Token talab qilinmaydigan (va yuborilmasligi kerak bo'lgan) yo'llar.
  static const _publicAuthPaths = {
    '/user/token/',
    '/user/token-refresh/',
    '/user/register/',
  };

  static const _retriedKey = 'retried';

  final TokenStorage _storage;
  final Dio _dio;

  /// Interceptorsiz klient: token yangilash va qayta urinish uchun.
  final Dio _plain;

  AuthTokens? _tokens;
  Future<void>? _refreshing;

  /// Refresh token ham eskirganda chaqiriladi.
  void Function()? onSessionExpired;

  bool get hasSession => _tokens != null;

  Future<void> restoreSession() async => _tokens = await _storage.read();

  Future<void> saveSession(AuthTokens tokens) async {
    _tokens = tokens;
    await _storage.write(tokens);
  }

  Future<void> clearSession() async {
    _tokens = null;
    await _storage.clear();
  }

  Future<Object?> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) => _send('POST', path, body: body, query: query);

  Future<Object?> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Object?> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Object?> delete(String path, {Map<String, dynamic>? query}) =>
      _send('DELETE', path, query: query);

  Future<Object?> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final tokens = _tokens;
    if (tokens != null && !_publicAuthPaths.contains(options.path)) {
      options.headers['Authorization'] = 'Bearer ${tokens.access}';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final sentAuth = request.headers['Authorization'];

    if (error.response?.statusCode != 401 ||
        sentAuth == null ||
        request.extra[_retriedKey] == true) {
      return handler.next(error);
    }

    try {
      // So'rov yuborilgandan keyin token allaqachon yangilangan bo'lsa,
      // qayta refresh qilmaymiz.
      final current = _tokens;
      if (current != null && sentAuth == 'Bearer ${current.access}') {
        // Bir vaqtda kelgan bir nechta 401 uchun bitta refresh yetarli.
        await (_refreshing ??= _refresh().whenComplete(
          () => _refreshing = null,
        ));
      }

      request.extra[_retriedKey] = true;
      final tokens = _tokens;
      if (tokens == null) {
        // Sessiya tugagan: ochiq endpointlar tokensiz baribir ishlaydi.
        request.headers.remove('Authorization');
      } else {
        request.headers['Authorization'] = 'Bearer ${tokens.access}';
      }
      handler.resolve(await _plain.fetch<Object?>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _refresh() async {
    final current = _tokens;
    if (current == null) return;
    try {
      final response = await _plain.post<Object?>(
        '/user/token-refresh/',
        data: {'refresh': current.refresh},
      );
      final data = asMap(response.data);
      final access = asString(data?['access']);
      if (access.isEmpty) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Refresh javobida access token yo\'q',
        );
      }
      // Kutish paytida foydalanuvchi chiqib ketgan bo'lishi mumkin.
      if (!identical(_tokens, current)) return;
      await saveSession(
        AuthTokens(
          access: access,
          refresh: asString(data?['refresh'], current.refresh),
        ),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // Tarmoq xatosida sessiyani o'chirmaymiz.
      if (status != 400 && status != 401) rethrow;
      if (!identical(_tokens, current)) return;
      await clearSession();
      onSessionExpired?.call();
    }
  }
}
