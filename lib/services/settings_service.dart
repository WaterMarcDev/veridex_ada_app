import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _keyBackendUrl = 'veridex_ada_backend_url';
  static const String _keyDefaultScope = 'veridex_ada_default_scope';

  static const String defaultBackendUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://wmttest.co.in',
  );

  final SharedPreferences _prefs;
  static String? _envFileUrl;

  SettingsService(this._prefs);

  static Future<SettingsService> init() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final envContent = await rootBundle.loadString('.env');
      for (final line in envContent.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.startsWith('API_URL=')) {
          final url = trimmed.substring('API_URL='.length).trim();
          if (url.isNotEmpty) {
            _envFileUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
          }
          break;
        }
      }
    } catch (_) {
      // .env not bundled or unreadable, defaults will be used
    }

    return SettingsService(prefs);
  }

  String get backendUrl {
    return _prefs.getString(_keyBackendUrl) ?? _envFileUrl ?? defaultBackendUrl;
  }

  Future<void> setBackendUrl(String url) async {
    var trimmed = url.trim();
    if (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    await _prefs.setString(_keyBackendUrl, trimmed);
  }

  int get defaultScope {
    return _prefs.getInt(_keyDefaultScope) ?? 1;
  }

  Future<void> setDefaultScope(int scope) async {
    await _prefs.setInt(_keyDefaultScope, scope);
  }

  Future<void> resetToDefaults() async {
    await _prefs.remove(_keyBackendUrl);
    await _prefs.remove(_keyDefaultScope);
  }
}

