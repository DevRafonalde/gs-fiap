import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/api_client.dart';
import '../../data/datasources/sentinela_api.dart';
import '../../domain/entities/app_user.dart';

enum AuthStatus { unknown, anonymous, authenticated }

/// Estado de autenticacao. Persiste o token JWT em SharedPreferences e
/// restaura a sessao ao abrir o app.
class AuthProvider extends ChangeNotifier {
  final SentinelaApi api;
  final ApiClient client;
  AuthProvider({required this.api, required this.client});

  static const _kToken = 'sentinela_token';

  AuthStatus _status = AuthStatus.unknown;
  AuthStatus get status => _status;

  AppUser? _user;
  AppUser? get user => _user;

  String? _error;
  String? get error => _error;

  bool _busy = false;
  bool get busy => _busy;

  bool get isCivilDefense => _user?.isCivilDefense ?? false;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    if (token == null) {
      _status = AuthStatus.anonymous;
      notifyListeners();
      return;
    }
    client.setToken(token);
    try {
      _user = await api.me();
      _status = AuthStatus.authenticated;
    } catch (_) {
      client.setToken(null);
      await prefs.remove(_kToken);
      _status = AuthStatus.anonymous;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _run(() => api.login(email, password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _run(() => api.register(
          name: name,
          email: email,
          password: password,
        ));
  }

  Future<bool> _run(Future<(String, AppUser)> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final (token, user) = await action();
      _user = user;
      _status = AuthStatus.authenticated;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kToken, token);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'Nao foi possivel conectar ao servidor.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    client.setToken(null);
    _user = null;
    _status = AuthStatus.anonymous;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    notifyListeners();
  }
}
