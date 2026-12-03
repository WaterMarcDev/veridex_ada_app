import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/scan_provider.dart';
import 'providers/widget_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsService = await SettingsService.init();
  final apiService = ApiService(baseUrl: settingsService.backendUrl);
  final authProvider = AuthProvider(apiService);
  final scanProvider = ScanProvider(apiService);

  await authProvider.init();
  scanProvider.checkServerHealth();
  if (authProvider.isAuthenticated) {
    scanProvider.loadAllScans();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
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
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'VeriDex ADA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: auth.isInitializing
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              ),
            )
          : auth.isAuthenticated
              ? MainScreen(settingsService: settingsService)
              : LoginScreen(settingsService: settingsService),
    );
  }
}
