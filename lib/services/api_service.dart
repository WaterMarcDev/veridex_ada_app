import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/auth_models.dart';
import '../models/scan_models.dart';

class ApiService {
  String baseUrl;
  String? Function()? _getAccessToken;
  Future<bool> Function()? _onRefreshToken;
  Future<void> Function()? _onUnauthorized;

  ApiService({required this.baseUrl});

  void configureAuth({
    required String? Function() getAccessToken,
    required Future<bool> Function() onRefreshToken,
    required Future<void> Function() onUnauthorized,
  }) {
    _getAccessToken = getAccessToken;
    _onRefreshToken = onRefreshToken;
    _onUnauthorized = onUnauthorized;
  }

  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  String get _apiBase => '$baseUrl/api';

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _getAccessToken?.call();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, String> get currentAuthHeaders {
    final token = _getAccessToken?.call();
    if (token != null && token.isNotEmpty) {
      return {'Authorization': 'Bearer $token'};
    }
    return const {};
  }

  Future<http.Response> _sendWithRefresh(
    Future<http.Response> Function() requestFn, {
    bool allowRefresh = true,
  }) async {
    var response = await requestFn();
    if (response.statusCode == 401 && allowRefresh && _onRefreshToken != null) {
      final refreshed = await _onRefreshToken!();
      if (refreshed) {
        response = await requestFn();
      } else {
        await _onUnauthorized?.call();
      }
    }
    return response;
  }

  // ==================== Auth Endpoints ====================

  Future<AuthResponseModel> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse('$_apiBase/auth/login'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthResponseModel.fromJson(data as Map<String, dynamic>);
    }
    throw Exception(data is Map && data['error'] != null
        ? data['error'].toString()
        : 'Login failed (HTTP ${response.statusCode})');
  }

  Future<AuthResponseModel> register(String name, String email, String password) async {
    final response = await http
        .post(
          Uri.parse('$_apiBase/auth/register'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'name': name, 'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthResponseModel.fromJson(data as Map<String, dynamic>);
    }
    throw Exception(data is Map && data['error'] != null
        ? data['error'].toString()
        : 'Registration failed (HTTP ${response.statusCode})');
  }

  Future<AuthResponseModel> refresh(String refreshToken) async {
    final response = await http
        .post(
          Uri.parse('$_apiBase/auth/refresh'),
          headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
          body: jsonEncode({'refreshToken': refreshToken}),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AuthResponseModel.fromJson(data as Map<String, dynamic>);
    }
    throw Exception('Session expired');
  }

  Future<void> logout(String? refreshToken, {String? overrideToken}) async {
    try {
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (overrideToken != null && overrideToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $overrideToken';
      }
      await http
          .post(
            Uri.parse('$_apiBase/auth/logout'),
            headers: headers,
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // Ignore errors on logout
    }
  }

  Future<UserModel> getMe() async {
    final response = await _sendWithRefresh(
      () => http.get(Uri.parse('$_apiBase/auth/me'), headers: _headers).timeout(const Duration(seconds: 10)),
    );
    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to fetch user profile (HTTP ${response.statusCode})');
  }

  // ==================== Health & Scans ====================

  Future<HealthResponse> getHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$_apiBase/health'), headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return HealthResponse.fromJson(data);
      }
      throw Exception('Server health check failed with HTTP ${response.statusCode}');
    } catch (e) {
      throw Exception('Could not connect to VeriDex ADA backend at $baseUrl: $e');
    }
  }

  Future<ScanResponse> createScan(ScanRequest request) async {
    try {
      final response = await _sendWithRefresh(
        () => http
            .post(
              Uri.parse('$_apiBase/scans'),
              headers: _headers,
              body: jsonEncode(request.toJson()),
            )
            .timeout(const Duration(seconds: 30)),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ScanResponse.fromJson(data as Map<String, dynamic>);
      }
      final errorMsg = data is Map && data['error'] != null
          ? data['error'].toString()
          : 'Failed to initiate scan (HTTP ${response.statusCode})';
      throw Exception(errorMsg);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error while starting audit: $e');
    }
  }

  Future<ScanResponse> getScan(String id) async {
    try {
      final response = await _sendWithRefresh(
        () => http.get(Uri.parse('$_apiBase/scans/$id'), headers: _headers).timeout(const Duration(seconds: 15)),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ScanResponse.fromJson(data as Map<String, dynamic>);
      }
      final errorMsg = data is Map && data['error'] != null
          ? data['error'].toString()
          : 'Failed to retrieve scan results (HTTP ${response.statusCode})';
      throw Exception(errorMsg);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error fetching scan $id: $e');
    }
  }

  Future<List<ScanResponse>> getAllScans({int limit = 100}) async {
    try {
      final response = await _sendWithRefresh(
        () => http
            .get(Uri.parse('$_apiBase/scans?limit=$limit'), headers: _headers)
            .timeout(const Duration(seconds: 15)),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((item) => ScanResponse.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to retrieve scan history (HTTP ${response.statusCode})');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Network error fetching history: $e');
    }
  }

  Future<void> deleteScan(String id) async {
    try {
      final response = await _sendWithRefresh(
        () => http.delete(Uri.parse('$_apiBase/scans/$id'), headers: _headers).timeout(const Duration(seconds: 15)),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to delete scan record (HTTP ${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error deleting scan: $e');
    }
  }

  Future<void> deleteAllScans() async {
    try {
      final response = await _sendWithRefresh(
        () => http.delete(Uri.parse('$_apiBase/scans'), headers: _headers).timeout(const Duration(seconds: 15)),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to clear scan history (HTTP ${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error clearing scans: $e');
    }
  }

  String getScanPdfUrl(String id) => '$_apiBase/scans/$id/report.pdf';

  String getScanCsvUrl(String id) => '$_apiBase/scans/$id/report.csv';

  // ==================== Widget Telemetry & Admin Endpoints ====================

  Future<UserWidgetSummaryModel> getMyWidgetSites() async {
    final response = await _sendWithRefresh(
      () => http.get(Uri.parse('$_apiBase/widget/my-sites'), headers: _headers).timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return UserWidgetSummaryModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load connected websites (HTTP ${response.statusCode})');
  }

  Future<AdminOverviewModel> getAdminOverview() async {
    final response = await _sendWithRefresh(
      () => http.get(Uri.parse('$_apiBase/admin/overview'), headers: _headers).timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AdminOverviewModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load admin overview (HTTP ${response.statusCode})');
  }

  Future<List<AdminUserSummaryModel>> getAdminUsers() async {
    final response = await _sendWithRefresh(
      () => http.get(Uri.parse('$_apiBase/admin/users'), headers: _headers).timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list.map((e) => AdminUserSummaryModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load users (HTTP ${response.statusCode})');
  }

  Future<void> updateAdminUserStatus(String userId, bool isActive) async {
    final response = await _sendWithRefresh(
      () => http
          .patch(
            Uri.parse('$_apiBase/admin/users/$userId/status'),
            headers: _headers,
            body: jsonEncode({'isActive': isActive}),
          )
          .timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = jsonDecode(response.body);
      throw Exception(body is Map && body['error'] != null
          ? body['error'].toString()
          : 'Failed to update user status');
    }
  }

  Future<AdminWidgetInventoryModel> getAdminWidgetSites() async {
    final response = await _sendWithRefresh(
      () => http.get(Uri.parse('$_apiBase/admin/widget-sites'), headers: _headers).timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return AdminWidgetInventoryModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load widget sites (HTTP ${response.statusCode})');
  }

  Future<void> blockWidgetSite(
    String hostname, {
    String? siteKey,
    bool globalBlock = true,
    String? reason,
  }) async {
    final response = await _sendWithRefresh(
      () => http
          .post(
            Uri.parse('$_apiBase/admin/widget-sites/block'),
            headers: _headers,
            body: jsonEncode({
              'hostname': hostname,
              'siteKey': siteKey,
              'globalBlock': globalBlock,
              'reason': reason,
            }),
          )
          .timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to block domain (HTTP ${response.statusCode})');
    }
  }

  Future<void> unblockWidgetSite(
    String hostname, {
    String? siteKey,
    bool globalUnblock = true,
  }) async {
    final response = await _sendWithRefresh(
      () => http
          .post(
            Uri.parse('$_apiBase/admin/widget-sites/unblock'),
            headers: _headers,
            body: jsonEncode({
              'hostname': hostname,
              'siteKey': siteKey,
              'globalUnblock': globalUnblock,
            }),
          )
          .timeout(const Duration(seconds: 15)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to unblock domain (HTTP ${response.statusCode})');
    }
  }
}
