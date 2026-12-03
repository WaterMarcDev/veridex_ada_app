import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_models.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  static const _keyAccessToken = 'veridex_access_token';
  static const _keyRefreshToken = 'veridex_refresh_token';
  static const _keyUserJson = 'veridex_user_json';

  final ApiService _apiService;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  UserModel? _user;
  String? _accessToken;
  String? _refreshToken;
  bool _isInitializing = true;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService) {
    _apiService.configureAuth(
      getAccessToken: () => _accessToken,
      onRefreshToken: refreshSession,
      onUnauthorized: _clearLocalSession,
    );
  }

  UserModel? get user => _user;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _accessToken != null && _accessToken!.isNotEmpty && _user != null;
  bool get isAdmin => _user?.isAdmin == true;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Map<String, String> get authHeaders {
    if (_accessToken == null || _accessToken!.isEmpty) return const {};
    return {'Authorization': 'Bearer $_accessToken'};
  }

  Future<void> init() async {
    _isInitializing = true;
    notifyListeners();

    try {
      _accessToken = await _storage.read(key: _keyAccessToken);
      _refreshToken = await _storage.read(key: _keyRefreshToken);
      final rawUser = await _storage.read(key: _keyUserJson);
      if (rawUser != null && rawUser.isNotEmpty) {
        _user = UserModel.fromJson(jsonDecode(rawUser) as Map<String, dynamic>);
      }

      if (isAuthenticated) {
        try {
          final fresh = await _apiService.getMe();
          _user = fresh;
          await _storage.write(key: _keyUserJson, value: jsonEncode(fresh.toJson()));
        } catch (_) {
          // Retain cached session if temporarily offline; 401 handler handles expiration
        }
      }
    } catch (e) {
      if (kDebugMode) print('Auth init error: $e');
    }

    _isInitializing = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = await _apiService.login(email, password);
      await _persistSession(auth);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = await _apiService.register(name, email, password);
      await _persistSession(auth);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> refreshSession() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) {
      await _clearLocalSession();
      return false;
    }

    try {
      final auth = await _apiService.refresh(_refreshToken!);
      await _persistSession(auth);
      notifyListeners();
      return true;
    } catch (_) {
      await _clearLocalSession();
      return false;
    }
  }

  Future<void> logout() async {
    final currentRefresh = _refreshToken;
    final currentAccess = _accessToken;
    await _clearLocalSession();
    if (currentAccess != null && currentAccess.isNotEmpty) {
      await _apiService.logout(currentRefresh, overrideToken: currentAccess);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _persistSession(AuthResponseModel auth) async {
    _accessToken = auth.accessToken;
    _refreshToken = auth.refreshToken;
    _user = auth.user;
    await _storage.write(key: _keyAccessToken, value: auth.accessToken);
    await _storage.write(key: _keyRefreshToken, value: auth.refreshToken);
    await _storage.write(key: _keyUserJson, value: jsonEncode(auth.user.toJson()));
  }

  Future<void> _clearLocalSession() async {
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyUserJson);
    notifyListeners();
  }
}
