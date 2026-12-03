import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_models.dart';
import '../providers/scan_provider.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0; // 0: Overview, 1: Users, 2: Widget Moderation
  bool _loading = true;
  String? _error;

  AdminOverviewModel? _overview;
  List<AdminUserSummaryModel> _users = [];
  AdminWidgetInventoryModel? _widgetInventory;
  final Set<String> _expandedUserIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = context.read<ScanProvider>().apiService;
      final results = await Future.wait([
        api.getAdminOverview(),
        api.getAdminUsers(),
        api.getAdminWidgetSites(),
      ]);

      if (!mounted) return;
      setState(() {
        _overview = results[0] as AdminOverviewModel;
        _users = results[1] as List<AdminUserSummaryModel>;
        _widgetInventory = results[2] as AdminWidgetInventoryModel;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _toggleUserStatus(AdminUserSummaryModel user) async {
    try {
      final api = context.read<ScanProvider>().apiService;
      await api.updateAdminUserStatus(user.id, !user.isActive);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.email} is now ${!user.isActive ? "active" : "suspended"}')),
        );
      }
      await _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _blockSite(String hostname, {String? siteKey}) async {
    final reasonCtrl = TextEditingController(text: 'Disabled by administrator');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Block Widget on $hostname', style: AppTheme.displaySerif(fontSize: 21)),
        content: TextField(
          controller: reasonCtrl,
          style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
          decoration: const InputDecoration(labelText: 'Block Reason (optional)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Block'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      final api = context.read<ScanProvider>().apiService;
      await api.blockWidgetSite(
        hostname,
        siteKey: siteKey,
        globalBlock: siteKey == null,
        reason: reasonCtrl.text.trim(),
      );
      await _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _unblockSite(String hostname, {String? siteKey}) async {
    try {
      final api = context.read<ScanProvider>().apiService;
      await api.unblockWidgetSite(
        hostname,
        siteKey: siteKey,
        globalUnblock: siteKey == null,
      );
      await _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  Future<void> _showBlockNewDomainDialog() async {
    final hostCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Block Domain Globally', style: AppTheme.displaySerif(fontSize: 22)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: hostCtrl,
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Website Hostname',
                  hintText: 'e.g. badsite.com',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  hintText: 'Policy violation',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Block Globally'),
          ),
        ],
      ),
    );

    if (ok == true && hostCtrl.text.trim().isNotEmpty && mounted) {
      try {
        await context.read<ScanProvider>().apiService.blockWidgetSite(
              hostCtrl.text.trim(),
              globalBlock: true,
              reason: reasonCtrl.text.trim(),
            );
        await _loadData();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e'), backgroundColor: AppTheme.error),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                      const Text(
                        'ADMINISTRATION',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Platform Governance', style: AppTheme.displaySerif(fontSize: 28)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _loadData,
                  icon: const Icon(Icons.refresh, color: AppTheme.textBody),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Segmented Tabs
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTabChip(0, 'Overview'),
                _buildTabChip(1, 'Users (${_users.length})'),
                _buildTabChip(2, 'Widgets (${_widgetInventory?.sites.length ?? 0})'),
              ],
            ),
            const SizedBox(height: 20),

            if (_error != null)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                ),
                child: Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 13)),
              ),

            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              )
            else if (_tab == 0)
              _buildOverviewTab()
            else if (_tab == 1)
              _buildUsersTab()
            else
              _buildWidgetsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildTabChip(int idx, String label) {
    final active = _tab == idx;
    return InkWell(
      onTap: () => setState(() => _tab = idx),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.primary.withValues(alpha: 0.14) : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: active ? AppTheme.primary : AppTheme.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppTheme.textWhite : AppTheme.textBody,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    final ov = _overview;
    if (ov == null) return const SizedBox.shrink();

    final maxFeat = ov.topFeatures.values.isEmpty
        ? 1
        : ov.topFeatures.values.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _kpiTile('Users', '${ov.totalUsers}', '${ov.activeUsers} active'),
            _kpiTile('Audits', '${ov.totalScans}', 'Avg ${ov.averageComplianceScore}/100'),
            _kpiTile('Active Sites', '${ov.activeWidgetSites7d}', '${ov.blockedWidgetSites} blocked'),
            _kpiTile('Widget Loads', '${ov.totalWidgetLoads}', '${ov.totalPanelOpens} opens'),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top Widget Accommodations', style: AppTheme.displaySerif(fontSize: 22)),
              const SizedBox(height: 12),
              if (ov.topFeatures.isEmpty)
                const Text('No widget telemetry recorded yet.', style: TextStyle(color: AppTheme.textMuted))
              else
                ...ov.topFeatures.entries.take(8).map((e) {
                  final frac = (e.value / maxFeat).clamp(0.05, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key.replaceAll('_', ' '), style: const TextStyle(color: AppTheme.textTitle, fontSize: 12.5)),
                            Text('${e.value}', style: AppTheme.mono(fontSize: 12, color: AppTheme.accent)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: frac,
                            minHeight: 5,
                            backgroundColor: AppTheme.bgInput,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpiTile(String label, String value, String sub) {
    return Container(
      width: 162,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: AppTheme.textMuted, fontSize: 10.5, letterSpacing: 1.0)),
          const SizedBox(height: 4),
          Text(value, style: AppTheme.displaySerif(fontSize: 28, color: AppTheme.textWhite)),
          Text(sub, style: const TextStyle(color: AppTheme.textBody, fontSize: 11.5)),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Column(
      children: _users.map((u) {
        final expanded = _expandedUserIds.contains(u.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(10),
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
                        Text(u.name, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w700, fontSize: 14)),
                        Text(u.email, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (u.isActive ? AppTheme.success : AppTheme.error).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      u.isActive ? 'ACTIVE' : 'SUSPENDED',
                      style: TextStyle(
                        color: u.isActive ? AppTheme.success : AppTheme.error,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text('Audits: ${u.scanCount}', style: AppTheme.mono(fontSize: 12, color: AppTheme.textBody)),
                  Text('Avg Score: ${u.scanCount > 0 ? u.averageScore : "—"}', style: AppTheme.mono(fontSize: 12, color: AppTheme.textBody)),
                  Text('Sites: ${u.widgetSiteCount} (${u.totalWidgetLoads} loads)', style: AppTheme.mono(fontSize: 12, color: AppTheme.accent)),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (u.widgetSites.isNotEmpty)
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          if (expanded) {
                            _expandedUserIds.remove(u.id);
                          } else {
                            _expandedUserIds.add(u.id);
                          }
                        });
                      },
                      child: Text(expanded ? 'Hide Sites' : 'View Sites'),
                    ),
                  if (!u.isAdmin)
                    OutlinedButton(
                      onPressed: () => _toggleUserStatus(u),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: u.isActive ? AppTheme.error : AppTheme.success,
                      ),
                      child: Text(u.isActive ? 'Suspend' : 'Restore'),
                    ),
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 8),
                ...u.widgetSites.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${s.hostname} (${s.totalLoads} loads)',
                              style: const TextStyle(color: AppTheme.textWhite, fontSize: 12.5),
                            ),
                          ),
                          TextButton(
                            onPressed: () => s.isBlocked
                                ? _unblockSite(s.hostname, siteKey: s.siteKey)
                                : _blockSite(s.hostname, siteKey: s.siteKey),
                            child: Text(
                              s.isBlocked ? 'Unblock' : 'Block',
                              style: TextStyle(color: s.isBlocked ? AppTheme.success : AppTheme.error),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWidgetsTab() {
    final inv = _widgetInventory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _showBlockNewDomainDialog,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            icon: const Icon(Icons.block, size: 17),
            label: const Text('Block a Website Domain Globally'),
          ),
        ),
        const SizedBox(height: 16),

        if (inv != null && inv.blockedDomains.isNotEmpty) ...[
          Text('Global Blocklist', style: AppTheme.displaySerif(fontSize: 20)),
          const SizedBox(height: 8),
          ...inv.blockedDomains.map((b) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.domain, style: const TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.w700)),
                          Text(b.reason ?? 'Blocked by admin', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5)),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _unblockSite(b.domain),
                      child: const Text('Unblock'),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
        ],

        Text('All Widget Installations', style: AppTheme.displaySerif(fontSize: 20)),
        const SizedBox(height: 8),
        if (inv == null || inv.sites.isEmpty)
          const Text('No widget installations detected yet.', style: TextStyle(color: AppTheme.textMuted))
        else
          ...inv.sites.map((site) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(site.hostname, style: const TextStyle(color: AppTheme.textTitle, fontWeight: FontWeight.w700)),
                          Text(
                            '${site.userEmail ?? site.userId} · ${site.totalLoads} loads',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => site.isBlocked
                          ? _unblockSite(site.hostname, siteKey: site.siteKey)
                          : _blockSite(site.hostname, siteKey: site.siteKey),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: site.isBlocked ? AppTheme.success : AppTheme.error,
                      ),
                      child: Text(site.isBlocked ? 'Unblock' : 'Block'),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
