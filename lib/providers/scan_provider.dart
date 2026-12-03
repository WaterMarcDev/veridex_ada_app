import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/scan_models.dart';
import '../services/api_service.dart';

class ScanProvider with ChangeNotifier {
  final ApiService _apiService;

  List<ScanResponse> _scans = [];
  ScanResponse? _activeScan;
  bool _isLoading = false;
  bool _isStartingScan = false;
  String? _errorMessage;
  bool? _isServerHealthy;
  String? _serverVersion;

  Timer? _pollingTimer;

  ScanProvider(this._apiService);

  ApiService get apiService => _apiService;

  List<ScanResponse> get scans => _scans;
  ScanResponse? get activeScan => _activeScan;
  bool get isLoading => _isLoading;
  bool get isStartingScan => _isStartingScan;
  bool get isPolling => _pollingTimer != null && _pollingTimer!.isActive;
  String? get errorMessage => _errorMessage;
  bool? get isServerHealthy => _isServerHealthy;
  String? get serverVersion => _serverVersion;

  int get totalScans => _scans.length;

  int get avgScore {
    final completed = _scans.where((s) => s.isCompleted && s.result != null).toList();
    if (completed.isEmpty) return 0;
    final sum = completed.fold<int>(0, (total, s) => total + s.result!.score);
    return (sum / completed.length).round();
  }

  int get recentScans24h {
    final dayAgo = DateTime.now().subtract(const Duration(hours: 24));
    return _scans.where((s) => s.createdAt.isAfter(dayAgo)).length;
  }

  void updateApiBaseUrl(String newUrl) {
    _apiService.updateBaseUrl(newUrl);
    checkServerHealth();
    loadAllScans();
  }

  Future<void> checkServerHealth() async {
    try {
      final health = await _apiService.getHealth();
      _isServerHealthy = health.status.toLowerCase() == 'healthy' || health.status.toLowerCase() == 'ok';
      _serverVersion = health.version;
    } catch (_) {
      _isServerHealthy = false;
    }
    notifyListeners();
  }

  Future<void> loadAllScans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _scans = await _apiService.getAllScans(limit: 100);
      _scans.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<ScanResponse?> startNewAudit(String url, int maxPages, {String standard = 'all'}) async {
    _isStartingScan = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final req = ScanRequest(url: url, maxPages: maxPages, standard: standard);
      final scan = await _apiService.createScan(req);
      _activeScan = scan;
      _isStartingScan = false;
      notifyListeners();

      // Automatically begin polling until scan completes
      startPolling(scan.id);
      loadAllScans();
      return scan;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isStartingScan = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> loadScanDetails(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activeScan = await _apiService.getScan(id);
      _isLoading = false;
      notifyListeners();

      if (_activeScan != null && (_activeScan!.isPending || _activeScan!.isScanning)) {
        startPolling(id);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _isPollInFlight = false;

  void startPolling(String scanId) {
    stopPolling();

    _pollingTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) async {
      if (_isPollInFlight) return;
      _isPollInFlight = true;
      try {
        final updated = await _apiService.getScan(scanId);
        _activeScan = updated;

        // Update in history list if present
        final idx = _scans.indexWhere((s) => s.id == scanId);
        if (idx != -1) {
          _scans[idx] = updated;
        }

        notifyListeners();

        if (updated.isCompleted || updated.isFailed) {
          stopPolling();
          loadAllScans();
        }
      } catch (e) {
        if (kDebugMode) {
          print('Polling error: $e');
        }
      } finally {
        _isPollInFlight = false;
      }
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<bool> deleteScan(String id) async {
    try {
      await _apiService.deleteScan(id);
      _scans.removeWhere((s) => s.id == id);
      if (_activeScan?.id == id) {
        _activeScan = null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAllScans() async {
    try {
      await _apiService.deleteAllScans();
      _scans.clear();
      _activeScan = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  String getPdfDownloadUrl(String id) {
    return _apiService.getScanPdfUrl(id);
  }

  String getCsvDownloadUrl(String id) {
    return _apiService.getScanCsvUrl(id);
  }

  void clearSessionData() {
    stopPolling();
    _scans = [];
    _activeScan = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}

