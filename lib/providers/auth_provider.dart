import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/profile.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._users) {
    _api.onSessionExpired = _reset;
  }

  final ApiClient _api;
  final UserService _users;

  bool _loggedIn = false;
  Profile? _profile;
  String? _profileError;

  bool get isLoggedIn => _loggedIn;
  Profile? get profile => _profile;
  String? get profileError => _profileError;

  /// Ilova ochilganda saqlangan sessiyani tiklaydi.
  Future<void> restore() async {
    try {
      await _api.restoreSession();
    } catch (e) {
      // Himoyalangan xotira o'qilmasa, mehmon sifatida davom etamiz.
      debugPrint('Sessiyani tiklab bo\'lmadi: $e');
    }
    _loggedIn = _api.hasSession;
    notifyListeners();
    if (_loggedIn) await loadProfile();
  }

  Future<void> login(String emailOrPhone, String password) async {
    final tokens = await _users.login(
      emailOrPhone: emailOrPhone,
      password: password,
    );
    await _api.saveSession(tokens);
    _loggedIn = true;
    notifyListeners();
    await loadProfile();
  }

  Future<void> logout() async {
    await _api.clearSession();
    _reset();
  }

  Future<void> loadProfile() async {
    _profileError = null;
    notifyListeners();
    try {
      final profile = await _users.profile();
      if (!_loggedIn) return;
      _profile = profile;
    } on ApiException catch (e) {
      _profileError = e.message;
    }
    notifyListeners();
  }

  /// Hamma maydon to'ldirilgan bo'lsa PUT, aks holda PATCH.
  Future<void> updateProfile(Map<String, String> fields) async {
    const all = ['first_name', 'last_name', 'email', 'phone', 'address'];
    if (all.every(fields.containsKey)) {
      await _users.replaceProfile(fields);
    } else {
      await _users.updateProfile(fields);
    }
    await loadProfile();
  }

  Future<void> changePassword(String password) =>
      _users.updateProfile({'password': password});

  void _reset() {
    _loggedIn = false;
    _profile = null;
    _profileError = null;
    notifyListeners();
  }
}
