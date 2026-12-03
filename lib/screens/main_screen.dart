import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_header.dart';
import 'admin_screen.dart';
import 'history_screen.dart';
import 'install_widget_screen.dart';
import 'new_audit_screen.dart';
import 'overview_screen.dart';
import 'scan_results_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  final SettingsService settingsService;

  const MainScreen({super.key, required this.settingsService});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentTabIndex = 0;
  String? _selectedScanId;

  void _onSelectTab(int index) {
    setState(() {
      _currentTabIndex = index;
    });
  }

  void _onAuditStarted(String scanId) {
    setState(() {
      _selectedScanId = scanId;
      _currentTabIndex = 2; // Scan Results tab
    });
  }

  void _onViewScan(String scanId) {
    setState(() {
      _selectedScanId = scanId;
      _currentTabIndex = 2; // Scan Results tab
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final List<Widget> screens = [
      OverviewScreen(
        onNavigateTab: _onSelectTab,
        onViewScan: _onViewScan,
      ),
      NewAuditScreen(
        onAuditStarted: _onAuditStarted,
      ),
      ScanResultsScreen(
        scanId: _selectedScanId,
        onStartNewScan: () => _onSelectTab(1),
      ),
      HistoryScreen(
        onViewReport: _onViewScan,
        onStartNewAudit: () => _onSelectTab(1),
      ),
      InstallWidgetScreen(
        settingsService: widget.settingsService,
      ),
      if (isAdmin) const AdminScreen(),
      SettingsScreen(
        settingsService: widget.settingsService,
      ),
    ];

    final settingsIndex = screens.length - 1;
    final activeIndex = _currentTabIndex.clamp(0, screens.length - 1);

    final railDestinations = <NavigationRailDestination>[
      const NavigationRailDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: Text('Overview'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.bolt_outlined),
        selectedIcon: Icon(Icons.bolt),
        label: Text('New Audit'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.bar_chart_outlined),
        selectedIcon: Icon(Icons.bar_chart),
        label: Text('Results'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history),
        label: Text('History'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.code_outlined),
        selectedIcon: Icon(Icons.code),
        label: Text('Widget'),
      ),
      if (isAdmin)
        const NavigationRailDestination(
          icon: Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: Icon(Icons.admin_panel_settings),
          label: Text('Admin'),
        ),
      const NavigationRailDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: Text('Settings'),
      ),
    ];

    final bottomItems = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_outlined),
        activeIcon: Icon(Icons.dashboard),
        label: 'Overview',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.bolt_outlined),
        activeIcon: Icon(Icons.bolt),
        label: 'Audit',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.bar_chart_outlined),
        activeIcon: Icon(Icons.bar_chart),
        label: 'Results',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.history_outlined),
        activeIcon: Icon(Icons.history),
        label: 'History',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.code_outlined),
        activeIcon: Icon(Icons.code),
        label: 'Widget',
      ),
      if (isAdmin)
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings),
          label: 'Admin',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.settings_outlined),
        activeIcon: Icon(Icons.settings),
        label: 'Settings',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850 && constraints.maxHeight >= 500;

        if (isDesktop) {
          return Scaffold(
            appBar: AppBar(
              title: BrandHeader(
                onSettingsTap: () => _onSelectTab(settingsIndex),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(color: AppTheme.border, height: 1),
              ),
            ),
            body: Row(
              children: [
                SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        backgroundColor: AppTheme.bgNav,
                        selectedIndex: activeIndex,
                        onDestinationSelected: _onSelectTab,
                        labelType: constraints.maxHeight < 600
                            ? NavigationRailLabelType.selected
                            : NavigationRailLabelType.all,
                        selectedLabelTextStyle: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        unselectedLabelTextStyle: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                        selectedIconTheme: const IconThemeData(color: AppTheme.primary),
                        unselectedIconTheme: const IconThemeData(color: AppTheme.textMuted),
                        destinations: railDestinations,
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1, color: AppTheme.border),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: IndexedStack(
                        index: activeIndex,
                        children: screens,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: BrandHeader(
              onSettingsTap: () => _onSelectTab(settingsIndex),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(color: AppTheme.border, height: 1),
            ),
          ),
          body: IndexedStack(
            index: activeIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: BottomNavigationBar(
                currentIndex: activeIndex,
                onTap: _onSelectTab,
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppTheme.bgNav,
                selectedItemColor: AppTheme.primary,
                unselectedItemColor: AppTheme.textMuted,
                selectedFontSize: 10,
                unselectedFontSize: 9,
                iconSize: 20,
                items: bottomItems,
              ),
            ),
          ),
        );
      },
    );
  }
}
