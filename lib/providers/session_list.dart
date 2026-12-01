import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/api_exception.dart';

/// Faqat tizimga kirgan foydalanuvchiga tegishli ro'yxat (savat, istaklar).
/// Kirganda serverdan yuklanadi, chiqqanda tozalanadi.
abstract class SessionList<T> extends ChangeNotifier {
  List<T> _items = [];
  bool _loggedIn = false;
  bool _loading = false;
  String? _error;
  int _session = 0;
  int _request = 0;

  List<T> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  @protected
  set items(List<T> value) => _items = value;

  @protected
  int get session => _session;

  @protected
  Future<List<T>> fetch();

  void syncAuth(bool loggedIn) {
    if (loggedIn == _loggedIn) return;
    _loggedIn = loggedIn;
    _session++;
    // Provider `update` build paytida chaqiriladi, shuning uchun kechiktiramiz.
    scheduleMicrotask(() {
      _items = [];
      _error = null;
      _loading = false;
      notifyListeners();
      if (_loggedIn) load();
    });
  }

  Future<void> load() async {
    if (!_loggedIn) return;
    final session = _session;
    final request = ++_request;
    // Eskirgan javob yangisining ustiga yozilmasligi kerak.
    bool stale() => session != _session || request != _request;

    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await fetch();
      if (stale()) return;
      _items = result;
    } on ApiException catch (e) {
      if (stale()) return;
      _error = e.message;
    } catch (e) {
      if (stale()) return;
      _error = 'Javobni o\'qib bo\'lmadi: $e';
    }
    _loading = false;
    notifyListeners();
  }
}
