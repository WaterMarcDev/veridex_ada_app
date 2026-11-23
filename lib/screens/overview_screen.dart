import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/score_circle.dart';

class OverviewScreen extends StatelessWidget {
  final Function(int) onNavigateTab;
  final Function(String) onViewScan;

  const OverviewScreen({
    super.key,
    required this.onNavigateTab,
    required this.onViewScan,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScanProvider>();

    return RefreshIndicator(
      color: AppTheme.primary,
      backgroundColor: AppTheme.bgCard,
      onRefresh: () async {
        await provider.checkServerHealth();
        await provider.loadAllScans();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'ENTERPRISE ACCESSIBILITY',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.5,
                ),
                children: [
                  TextSpan(
                    text: 'Trusted Intelligence.\n',
                    style: TextStyle(color: AppTheme.textTitle),
                  ),
                  TextSpan(
                    text: 'Accessibility Transformed.',
                    style: TextStyle(color: AppTheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Modern technology for the future of digital accessibility. VeriDex ADA combines automated browser telemetry and WCAG heuristics to help teams modernize compliance, mitigate legal risk, and achieve accessible digital outcomes.',
              style: TextStyle(
                color: AppTheme.textBody,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // Hero CTA Actions
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => onNavigateTab(1), // Go to New Audit
                  icon: const Icon(Icons.bolt, size: 18),
                  label: const Text('Start New Audit'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onNavigateTab(4), // Go to Install Widget
                  icon: const Icon(Icons.code, size: 18),
                  label: const Text('Install Widget'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Stats Grid (3 Metrics Cards)
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 650;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: isWide ? (constraints.maxWidth - 32) / 3 : constraints.maxWidth,
                      child: _buildStatCard(
                        value: '${provider.totalScans}',
                        label: 'Total Audits Performed',
                        icon: Icons.fact_check_outlined,
                        color: AppTheme.primary,
                      ),
                    ),
                    SizedBox(
                      width: isWide ? (constraints.maxWidth - 32) / 3 : constraints.maxWidth,
                      child: _buildStatCard(
                        value: '${provider.avgScore}',
                        label: 'Average Compliance Score',
                        icon: Icons.speed,
                        color: AppTheme.getScoreColor(provider.avgScore),
                      ),
                    ),
                    SizedBox(
                      width: isWide ? (constraints.maxWidth - 32) / 3 : constraints.maxWidth,
                      child: _buildStatCard(
                        value: '${provider.recentScans24h}',
                        label: 'Scans in Last 24 Hours',
                        icon: Icons.history,
                        color: AppTheme.accent,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 36),

            // Latest Completed Audit Quick Card (if any)
            if (provider.scans.isNotEmpty) ...[
              _buildLatestAuditCard(context, provider),
              const SizedBox(height: 36),
            ],

            // Capabilities Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'PLATFORM CAPABILITIES',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Engineered for Enterprise Compliance',
              style: TextStyle(
                color: AppTheme.textTitle,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 18),

            // 4 Capability Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoCol = constraints.maxWidth > 550;
                final cardWidth = isTwoCol ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _buildCapabilityCard(
                        icon: Icons.language,
                        title: 'Real Browser Telemetry',
                        desc: 'Playwright headless Chromium automation with live in-memory axe-core accessibility engine evaluation.',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildCapabilityCard(
                        icon: Icons.security,
                        title: 'Security & SSRF Defense',
                        desc: 'Multi-tier URL validation, cloud metadata blocking, and private IPv4/IPv6 loopback filtration.',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildCapabilityCard(
                        icon: Icons.analytics_outlined,
                        title: 'Impact-Weighted Scoring',
                        desc: 'WCAG 2.1 Level A & AA reports with severity deductions, affected DOM selectors, and remediation links.',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildCapabilityCard(
                        icon: Icons.accessibility_new,
                        title: 'Instant Remediation Widget',
                        desc: 'Zero-dependency Shadow DOM embed providing 18+ accommodations, voice screen reader, and 5 one-click accessibility profiles.',
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, size: 24, color: color.withValues(alpha: 0.7)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestAuditCard(BuildContext context, ScanProvider provider) {
    final latest = provider.scans.first;
    final score = latest.result?.score ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 440;

        return Container(
          padding: const EdgeInsets.all(18),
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
                  const Flexible(
                    child: Text(
                      'LATEST AUDIT ACTIVITY',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    latest.isCompleted ? 'Completed' : latest.status.toUpperCase(),
                    style: TextStyle(
                      color: latest.isCompleted ? AppTheme.success : AppTheme.warning,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (latest.result != null)
                    ScoreCircle(score: score, size: 50, label: '')
                  else
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.bgInput,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Icon(Icons.sync, size: 20, color: AppTheme.warning),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          latest.url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textTitle,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          latest.result != null
                              ? '${latest.result!.violationCount} violations · ${latest.result!.passCount} passes'
                              : 'Audit in progress...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isCompact) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => onViewScan(latest.id),
                      child: const Text('View Report'),
                    ),
                  ],
                ],
              ),
              if (isCompact) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => onViewScan(latest.id),
                    child: const Text('View Report'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCapabilityCard({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 22, color: AppTheme.primary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textTitle,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            desc,
            style: const TextStyle(
              color: AppTheme.textBody,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
