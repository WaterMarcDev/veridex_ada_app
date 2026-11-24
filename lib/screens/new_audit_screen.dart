import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../theme/app_theme.dart';

class NewAuditScreen extends StatefulWidget {
  final Function(String scanId) onAuditStarted;

  const NewAuditScreen({super.key, required this.onAuditStarted});

  @override
  State<NewAuditScreen> createState() => _NewAuditScreenState();
}

class _NewAuditScreenState extends State<NewAuditScreen> {
  final _urlController = TextEditingController();
  int _maxPages = 1;
  String _standard = 'all';

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _setSampleUrl(String url) {
    setState(() {
      _urlController.text = url;
    });
  }

  String _normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  Future<void> _submitAudit() async {
    var url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a target URL')),
      );
      return;
    }

    url = _normalizeUrl(url);
    _urlController.text = url;

    final provider = context.read<ScanProvider>();
    final scan = await provider.startNewAudit(url, _maxPages, standard: _standard);

    if (scan != null && mounted) {
      widget.onAuditStarted(scan.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScanProvider>();
    final isLoading = provider.isStartingScan;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'AUTOMATED DIAGNOSTICS',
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
            'New Accessibility Audit',
            style: TextStyle(
              color: AppTheme.textTitle,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Run headless Chromium browser automation with axe-core evaluation',
            style: TextStyle(
              color: AppTheme.textBody,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 24),

          // Main Form Card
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
                  'Target Website URL',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _urlController,
                  enabled: !isLoading,
                  keyboardType: TextInputType.url,
                  style: const TextStyle(color: AppTheme.textWhite, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'e.g. wikipedia.org, stripe.com, or yoursite.com',
                    prefixIcon: const Icon(Icons.link, color: AppTheme.textMuted, size: 20),
                    suffixIcon: _urlController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18, color: AppTheme.textMuted),
                            onPressed: () => setState(() => _urlController.clear()),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),

                // Quick test chips in responsive Wrap
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const Text(
                      'Quick Test:',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                    _buildQuickTestChip('w3.org', 'https://w3.org'),
                    _buildQuickTestChip('wikipedia.org', 'https://wikipedia.org'),
                    _buildQuickTestChip('gov.uk', 'https://gov.uk'),
                    _buildQuickTestChip('news.ycombinator.com', 'https://news.ycombinator.com'),
                  ],
                ),
                const SizedBox(height: 24),

                // Scope & Depth Options
                const Text(
                  'Audit Scope & Depth',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 500;
                    final cardWidth = isWide ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: _buildDepthCard(
                            depth: 1,
                            title: 'Single Page',
                            badge: '⚡ Fast (~2-4s)',
                            desc: 'Audits the exact target URL specified above',
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildDepthCard(
                            depth: 50,
                            title: 'Full Website',
                            badge: '🌐 Up to 50 Pages',
                            desc: 'Automatically crawls and audits all internal pages across the site',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Compliance Standards Selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Compliance Standard',
                        style: TextStyle(
                          color: AppTheme.textWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _standard == 'all'
                          ? 'Full Diagnostic'
                          : _standard.toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Filter audit rules against specific regulatory frameworks or run a full evaluation',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 550;
                    final halfWidth = (constraints.maxWidth - 12) / 2;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: constraints.maxWidth,
                          child: _buildStandardCard(
                            key: 'all',
                            title: 'Comprehensive Diagnostic (All Standards)',
                            badge: 'RECOMMENDED',
                            desc: 'Evaluates all available accessibility rules across WCAG 2.1, 2.2, and Section 508',
                            icon: Icons.auto_awesome,
                          ),
                        ),
                        SizedBox(
                          width: isWide ? halfWidth : constraints.maxWidth,
                          child: _buildStandardCard(
                            key: 'wcag21aa',
                            title: 'WCAG 2.1 Level AA',
                            badge: 'INDUSTRY BENCHMARK',
                            desc: 'Primary benchmark used in US ADA Title III court settlements and enterprise policies',
                            icon: Icons.gavel_outlined,
                          ),
                        ),
                        SizedBox(
                          width: isWide ? halfWidth : constraints.maxWidth,
                          child: _buildStandardCard(
                            key: 'wcag22aa',
                            title: 'WCAG 2.2 Level AA',
                            badge: 'LATEST (2024+)',
                            desc: 'Includes target sizes (24x24px), focus appearance, dragging movements, and auth',
                            icon: Icons.new_releases_outlined,
                          ),
                        ),
                        SizedBox(
                          width: isWide ? halfWidth : constraints.maxWidth,
                          child: _buildStandardCard(
                            key: 'section508',
                            title: 'Section 508',
                            badge: 'US FEDERAL',
                            desc: 'Rehabilitation Act requirement for US federal agencies, institutions, and contractors',
                            icon: Icons.account_balance_outlined,
                          ),
                        ),
                        SizedBox(
                          width: isWide ? halfWidth : constraints.maxWidth,
                          child: _buildStandardCard(
                            key: 'wcag2aa',
                            title: 'WCAG 2.0 Level AA',
                            badge: 'LEGACY',
                            desc: 'Foundational baseline standard for legacy systems and foundational accessibility checks',
                            icon: Icons.history_toggle_off,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Error message
                if (provider.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.error.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppTheme.error, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(color: AppTheme.error, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitAudit,
                    child: isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _maxPages > 1
                                    ? 'Crawling Full Website...'
                                    : 'Auditing Target...',
                              ),
                            ],
                          )
                        : Text(
                            _maxPages > 1
                                ? 'Start Full Website Audit'
                                : 'Start Single Page Audit',
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Informational Cards Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              final width = isWide ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: width,
                    child: _buildInfoCard(
                      icon: Icons.check_circle_outline,
                      title: 'What Gets Evaluated?',
                      items: [
                        'WCAG 2.1 Level A and AA standards coverage',
                        'Color contrast ratios across normal and large text',
                        'ARIA roles, attributes, landmarks, and tree hierarchy',
                        'Form control labels, missing alt text, and buttons',
                        'Keyboard focusability and tabindex validity',
                      ],
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _buildInfoCard(
                      icon: Icons.shield_outlined,
                      title: 'Enterprise Security & Privacy',
                      items: [
                        'SSRF defenses block localhost, private IPv4/IPv6, and metadata',
                        'Audits execute in isolated disposable Chromium contexts',
                        'Zero Personally Identifiable Information (PII) retention',
                        'Direct encrypted reporting and persistent audit records',
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTestChip(String label, String url) {
    return InkWell(
      onTap: () => _setSampleUrl(url),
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

  Widget _buildDepthCard({
    required int depth,
    required String title,
    required String badge,
    required String desc,
  }) {
    final isSelected = _maxPages == depth;

    return InkWell(
      onTap: () {
        setState(() {
          _maxPages = depth;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.08) : AppTheme.bgInput,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? AppTheme.primary : AppTheme.textTitle,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary.withValues(alpha: 0.2) : AppTheme.borderSubtle,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              style: const TextStyle(
                color: AppTheme.textBody,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required List<String> items,
  }) {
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
            children: [
              Icon(icon, size: 18, color: AppTheme.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textTitle,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: AppTheme.primary, fontSize: 14)),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: AppTheme.textBody,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStandardCard({
    required String key,
    required String title,
    required String badge,
    required String desc,
    required IconData icon,
  }) {
    final isSelected = _standard == key;

    return InkWell(
      onTap: () {
        setState(() {
          _standard = key;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.08) : AppTheme.bgInput,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? AppTheme.primary : AppTheme.textTitle,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primary.withValues(alpha: 0.2)
                        : AppTheme.borderSubtle,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textBody,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
