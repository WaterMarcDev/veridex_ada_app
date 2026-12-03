import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_provider.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsService settingsService;

  const SettingsScreen({super.key, required this.settingsService});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  bool _isTesting = false;
  String? _testResult;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.settingsService.backendUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    await widget.settingsService.setBackendUrl(url);
    if (mounted) {
      context.read<ScanProvider>().updateApiBaseUrl(url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backend API URL saved!')),
      );
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testResult = null;
      _testSuccess = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final provider = context.read<ScanProvider>();
      await provider.checkServerHealth();
      stopwatch.stop();

      final isHealthy = provider.isServerHealthy;
      setState(() {
        _isTesting = false;
        _testSuccess = isHealthy == true;
        if (isHealthy == true) {
          _testResult =
              'Connection Successful! (${stopwatch.elapsedMilliseconds}ms)\nStatus: Healthy · Version: ${provider.serverVersion ?? "1.0.0"}';
        } else {
          _testResult = 'Server responded but is not in healthy state.';
        }
      });
    } catch (e) {
      stopwatch.stop();
      setState(() {
        _isTesting = false;
        _testSuccess = false;
        _testResult = 'Connection Failed (${stopwatch.elapsedMilliseconds}ms):\n$e';
      });
    }
  }

  void _applyPreset(String presetUrl) {
    setState(() {
      _urlController.text = presetUrl;
    });
    _saveUrl();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user != null) ...[
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: AppTheme.displaySerif(fontSize: 24)),
                            Text(user.email, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (user.isAdmin ? AppTheme.accent : AppTheme.success).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            color: user.isAdmin ? AppTheme.accent : AppTheme.success,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Widget Site Key: ${user.widgetKey}', style: AppTheme.mono(fontSize: 11.5, color: AppTheme.textBody)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final scanProv = context.read<ScanProvider>();
                        await context.read<AuthProvider>().logout();
                        scanProv.clearSessionData();
                      },
                      icon: const Icon(Icons.logout, size: 16, color: AppTheme.error),
                      label: const Text('Sign Out', style: TextStyle(color: AppTheme.error)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'PLATFORM SETTINGS',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Backend Connection',
            style: TextStyle(
              color: AppTheme.textTitle,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Configure the REST API endpoint powering the accessibility scanner',
            style: TextStyle(
              color: AppTheme.textBody,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 24),

          // Configuration Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'API Base URL',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _urlController,
                  style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'https://wmttest.co.in',
                    prefixIcon: const Icon(Icons.dns_outlined, color: AppTheme.textMuted, size: 20),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.save, color: AppTheme.primary, size: 20),
                      tooltip: 'Save URL',
                      onPressed: _saveUrl,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Quick Presets in responsive Wrap
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const Text('Presets:', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    _buildPresetChip('wmttest.co.in (Live)', 'https://wmttest.co.in'),
                    _buildPresetChip('localhost:5000', 'http://localhost:5000'),
                    _buildPresetChip('10.0.2.2:5000 (Android)', 'http://10.0.2.2:5000'),
                  ],
                ),
                const SizedBox(height: 20),

                // Test Connection Buttons in responsive Wrap
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isTesting ? null : _testConnection,
                      icon: _isTesting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.network_check, size: 16),
                      label: Text(_isTesting ? 'Testing...' : 'Test Connection'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        widget.settingsService.resetToDefaults();
                        setState(() {
                          _urlController.text = SettingsService.defaultBackendUrl;
                        });
                        _saveUrl();
                      },
                      child: const Text('Reset Default'),
                    ),
                  ],
                ),

                if (_testResult != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _testSuccess == true
                          ? AppTheme.success.withValues(alpha: 0.12)
                          : AppTheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _testSuccess == true
                            ? AppTheme.success.withValues(alpha: 0.4)
                            : AppTheme.error.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _testResult!,
                      style: TextStyle(
                        color: _testSuccess == true ? AppTheme.success : AppTheme.error,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),

          // About Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About VeriDex ADA App',
                  style: TextStyle(
                    color: AppTheme.textTitle,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _buildAboutRow('Application Name', 'VeriDex ADA'),
                _buildAboutRow('Version', '1.0.0+1'),
                _buildAboutRow('Frontend Framework', 'Flutter 3.47 / Dart 3.13'),
                _buildAboutRow('Backend Engine', 'ASP.NET Core 10.0 (.NET 10)'),
                _buildAboutRow('Browser Driver', 'Playwright Chromium (v1.49.0)'),
                _buildAboutRow('Diagnostic Ruleset', 'axe-core 4.10.2 (WCAG 2.1 A & AA)'),
                _buildAboutRow('PDF Reporting', 'Chromium Print Vector Pipeline'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, String url) {
    return InkWell(
      onTap: () => _applyPreset(url),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.bgInput,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppTheme.accent,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildAboutRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppTheme.textBody,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
