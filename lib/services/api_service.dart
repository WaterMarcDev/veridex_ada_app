import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/scan_models.dart';

class ApiService {
  String baseUrl;

  ApiService({required this.baseUrl});

  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  String get _apiBase => '$baseUrl/api';

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<HealthResponse> getHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$_apiBase/health'), headers: _headers)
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
      final response = await http
          .post(
            Uri.parse('$_apiBase/scans'),
            headers: _headers,
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 30));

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
      final response = await http
          .get(Uri.parse('$_apiBase/scans/$id'), headers: _headers)
          .timeout(const Duration(seconds: 15));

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
      final response = await http
          .get(Uri.parse('$_apiBase/scans?limit=$limit'), headers: _headers)
          .timeout(const Duration(seconds: 15));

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
      final response = await http
          .delete(Uri.parse('$_apiBase/scans/$id'), headers: _headers)
          .timeout(const Duration(seconds: 15));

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
      final response = await http
          .delete(Uri.parse('$_apiBase/scans'), headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Failed to clear scan history (HTTP ${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Error clearing scans: $e');
    }
  }

  String getScanPdfUrl(String id) {
    return '$_apiBase/scans/$id/report.pdf';
  }

  String getScanCsvUrl(String id) {
    return '$_apiBase/scans/$id/report.csv';
  }
}

