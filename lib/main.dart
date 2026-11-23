import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/scan_provider.dart';
import 'providers/widget_provider.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize persistent settings
  final settingsService = await SettingsService.init();

  // Initialize API service with configured backend URL
  final apiService = ApiService(baseUrl: settingsService.backendUrl);

  // Initialize ScanProvider
  final scanProvider = ScanProvider(apiService);

  // Initial fetch of health and scan history
  scanProvider.checkServerHealth();
  scanProvider.loadAllScans();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: scanProvider),
        ChangeNotifierProvider(create: (_) => WidgetProvider()),
      ],
      child: VeridexAdaApp(settingsService: settingsService),
    ),
  );
}

class VeridexAdaApp extends StatelessWidget {
  final SettingsService settingsService;

  const VeridexAdaApp({super.key, required this.settingsService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeriDex ADA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: MainScreen(settingsService: settingsService),
    );
  }
}
