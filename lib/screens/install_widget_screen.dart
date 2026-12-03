import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/auth_models.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_provider.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';
import '../widgets/remediation_preview.dart';

class InstallWidgetScreen extends StatefulWidget {
  final SettingsService settingsService;

  const InstallWidgetScreen({super.key, required this.settingsService});

  @override
  State<InstallWidgetScreen> createState() => _InstallWidgetScreenState();
}

class _InstallWidgetScreenState extends State<InstallWidgetScreen> {
  late TextEditingController _baseUrlController;
  String _position = 'bottom-right';
  String _framework = 'html'; // 'html', 'react', 'vue'
  bool _copied = false;
  UserWidgetSummaryModel? _widgetSummary;
  bool _loadingSites = false;

  @override
  void initState() {
    super.initState();
    _baseUrlController = TextEditingController(text: widget.settingsService.backendUrl);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMySites());
  }

  Future<void> _loadMySites() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;
    setState(() => _loadingSites = true);
    try {
      final summary = await context.read<ScanProvider>().apiService.getMyWidgetSites();
      if (mounted) setState(() => _widgetSummary = summary);
    } catch (_) {
      // ignore silently on initial fetch
    } finally {
      if (mounted) setState(() => _loadingSites = false);
    }
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    super.dispose();
  }

  String _buildSnippet(String siteKey) {
    final rawBase = _baseUrlController.text.trim();
    final base = rawBase.replaceAll(RegExp(r'/+$'), '');
    final keyLineReact = siteKey.isNotEmpty ? '\n          data-site-key="$siteKey"' : '';
    final keyLineVue = siteKey.isNotEmpty ? "\n      'data-site-key': '$siteKey'," : '';
    final keyLineHtml = siteKey.isNotEmpty ? '\n  data-site-key="$siteKey"' : '';

    if (_framework == 'react') {
      return '''// Next.js (App Router: app/layout.tsx | Pages Router: pages/_app.tsx)
// Place inside the <body> tag before the closing </body> tag
import Script from 'next/script';

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Script
          src="$base/widget/veridex-ada.js"
          strategy="afterInteractive"
          data-api-base="$base"$keyLineReact
          data-position="$_position"
        />
      </body>
    </html>
  );
}''';
    } else if (_framework == 'vue') {
      return '''<!-- Nuxt 3 (app.vue) or Vue 3 index.html (before </body>) -->
<script setup lang="ts">
useHead({
  script: [
    {
      src: '$base/widget/veridex-ada.js',
      defer: true,
      'data-api-base': '$base',$keyLineVue
      'data-position': '$_position'
    }
  ]
});
</script>''';
    }

    return '''<!-- VeriDex ADA Accessibility Widget -->
<!-- Paste immediately before the closing </body> tag on all pages -->
<script
  src="$base/widget/veridex-ada.js"
  data-api-base="$base"$keyLineHtml
  data-position="$_position"
  defer
></script>
<!-- End VeriDex ADA Accessibility Widget -->''';
  }

  void _copySnippet(String siteKey) {
    Clipboard.setData(ClipboardData(text: _buildSnippet(siteKey)));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Widget embed snippet copied to clipboard!')),
    );
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final siteKey = context.watch<AuthProvider>().user?.widgetKey ?? '';
    final snippetText = _buildSnippet(siteKey);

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
              'EMBEDDABLE ACCESSIBILITY SUITE',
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
            'Install VeriDex ADA Widget',
            style: TextStyle(
              color: AppTheme.textTitle,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Deliver client-side accessibility remediation with 18+ accommodations & 5 profiles via a zero-dependency snippet',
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
                  'Deployment Configuration',
                  style: TextStyle(
                    color: AppTheme.textTitle,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Hosted VeriDex ADA Base URL',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _baseUrlController,
                  style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'https://YOUR-VERIDEX-ADA-DOMAIN.example',
                    prefixIcon: Icon(Icons.cloud_outlined, color: AppTheme.textMuted, size: 18),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Widget Dock Position',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgInput,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _position,
                      isExpanded: true,
                      dropdownColor: AppTheme.bgCard,
                      style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                      items: const [
                        DropdownMenuItem(value: 'bottom-right', child: Text('Bottom Right (Default)')),
                        DropdownMenuItem(value: 'bottom-left', child: Text('Bottom Left')),
                        DropdownMenuItem(value: 'top-right', child: Text('Top Right')),
                        DropdownMenuItem(value: 'top-left', child: Text('Top Left')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _position = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Code Snippet Card with Framework Tabs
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
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 360;
                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Framework & Platform Embed',
                            style: TextStyle(
                              color: AppTheme.textTitle,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () => _copySnippet(siteKey),
                            icon: Icon(_copied ? Icons.check : Icons.copy, size: 15),
                            label: Text(_copied ? 'Copied!' : 'Copy Snippet'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _copied ? AppTheme.success : AppTheme.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      );
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Framework & Platform Embed',
                            style: TextStyle(
                              color: AppTheme.textTitle,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () => _copySnippet(siteKey),
                          icon: Icon(_copied ? Icons.check : Icons.copy, size: 15),
                          label: Text(_copied ? 'Copied!' : 'Copy Snippet'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _copied ? AppTheme.success : AppTheme.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Framework Tabs
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFrameworkTab('html', 'HTML / WordPress', Icons.html),
                    _buildFrameworkTab('react', 'Next.js / React', Icons.code),
                    _buildFrameworkTab('vue', 'Vue 3 / Nuxt 3', Icons.layers),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.bgDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      snippetText,
                      style: AppTheme.mono(
                        fontSize: 12,
                        color: AppTheme.textWhite,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Where to Place the Code Guide Card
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
                const Row(
                  children: [
                    Icon(Icons.place_outlined, color: AppTheme.accentOrange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Where to Place the Code',
                        style: TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildPlacementStep(
                  '1. Standard HTML / Static Sites',
                  'Paste immediately before the closing </body> tag. The "defer" attribute guarantees non-blocking execution, ensuring zero impact on Largest Contentful Paint (LCP) and page load speed.',
                ),
                _buildPlacementStep(
                  '2. WordPress & CMS Platforms',
                  'Paste into your theme\'s footer.php right before </body>, or use any Header & Footer Scripts plugin (e.g., WPCode) inside the "Scripts in Footer" field.',
                ),
                _buildPlacementStep(
                  '3. Shopify & Webflow',
                  'In Shopify: Add to theme.liquid before </body>. In Webflow: Go to Project Settings -> Custom Code -> Footer Code (before </body>).',
                ),
                _buildPlacementStep(
                  '4. Next.js / React (Root Layout)',
                  'Add inside app/layout.tsx (App Router) or pages/_app.tsx. Use Next.js <Script strategy="afterInteractive" /> so it mounts smoothly after hydration.',
                ),
                _buildPlacementStep(
                  '5. Google Tag Manager (GTM)',
                  'Create a new "Custom HTML" tag with the snippet. Set the firing trigger to "DOM Ready" or "All Pages - Window Loaded".',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Interactive In-App Remediation Sandbox
          const RemediationPreview(),
          const SizedBox(height: 24),

          // My Connected Websites Telemetry Card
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Connected Websites', style: AppTheme.displaySerif(fontSize: 22)),
                          if (siteKey.isNotEmpty)
                            Text(
                              'Key: $siteKey',
                              style: AppTheme.mono(fontSize: 11, color: AppTheme.textMuted),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _loadingSites ? null : _loadMySites,
                      icon: _loadingSites
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
                            )
                          : const Icon(Icons.refresh, color: AppTheme.textBody, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_widgetSummary == null || _widgetSummary!.sites.isEmpty)
                  const Text(
                    'No websites have reported telemetry with your site key yet. Embed the snippet above and open your site to verify.',
                    style: TextStyle(color: AppTheme.textBody, fontSize: 12.5),
                  )
                else ...[
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text('Sites: ${_widgetSummary!.totalSites}', style: AppTheme.mono(fontSize: 12, color: AppTheme.textTitle)),
                      Text('Active (7d): ${_widgetSummary!.activeSites}', style: AppTheme.mono(fontSize: 12, color: AppTheme.success)),
                      Text('Loads: ${_widgetSummary!.totalLoads}', style: AppTheme.mono(fontSize: 12, color: AppTheme.accent)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._widgetSummary!.sites.map((s) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.bgInput,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.hostname, style: const TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.w700, fontSize: 13)),
                                  Text('${s.totalLoads} loads · ${s.panelOpens} opens', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (s.isBlocked ? AppTheme.error : AppTheme.success).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                s.isBlocked ? 'BLOCKED' : 'ACTIVE',
                                style: TextStyle(
                                  color: s.isBlocked ? AppTheme.error : AppTheme.success,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Technical Architecture & Host Safety Card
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
                const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppTheme.primary, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Technical Architecture & Host Safety',
                        style: TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTechNote(
                  'Defensive Process Guard',
                  'Includes an internal global window.process polyfill that prevents ReferenceError: process is not defined when loaded inside Next.js, React, or Vite host applications.',
                ),
                _buildTechNote(
                  'Shadow DOM Isolation (#veridex-ada-widget)',
                  'All widget styles, fonts, and controls mount into an encapsulated Shadow Root. Host CSS resets (Bootstrap, Tailwind) cannot distort widget layout, and widget styles never bleed into host page components.',
                ),
                _buildTechNote(
                  'Content Security Policy (CSP)',
                  'For enterprise sites enforcing strict CSP, simply add the script origin to script-src and connect-src directives.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // 4 Categorized Accommodation Showcase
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
                  '18+ Supported Remediation Capabilities',
                  style: TextStyle(
                    color: AppTheme.textTitle,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Organized across 4 accessibility domains for intuitive visitor empowerment',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 16),

                _buildCategoryHeader('1. Assistive Reading Tools', Icons.record_voice_over),
                _buildFeatureRow(Icons.volume_up, 'Voice Screen Reader TTS (Multi-speed 0.8x-1.5x with click-to-read)'),
                _buildFeatureRow(Icons.crop_landscape, 'Reading Mask / Focus Ruler (Horizontal focus spotlight guide)'),
                _buildFeatureRow(Icons.mouse, 'High-Contrast Large Cursor (High-visibility SVG mouse pointer)'),
                const SizedBox(height: 14),

                _buildCategoryHeader('2. 5 One-Click Accessibility Profiles', Icons.account_circle_outlined),
                _buildFeatureRow(Icons.flash_off, 'Seizure Safe Profile (Halts animations, videos, and rapid transitions)'),
                _buildFeatureRow(Icons.visibility, 'Vision Impaired Profile (High contrast, +2 font size, forced underlines)'),
                _buildFeatureRow(Icons.psychology, 'ADHD Friendly Profile (Focus ruler, highlighted headings, reduced noise)'),
                _buildFeatureRow(Icons.menu_book, 'Cognitive & Dyslexia Profile (Readable sans, wide spacing, heading tags)'),
                _buildFeatureRow(Icons.pan_tool, 'Motor Skills Profile (Large cursor, focus outlines, enlarged hit targets)'),
                const SizedBox(height: 14),

                _buildCategoryHeader('3. Typography & Layout Controls', Icons.text_fields),
                _buildFeatureRow(Icons.format_size, 'Text Scaling (-2 to +5 levels in 10% increments)'),
                _buildFeatureRow(Icons.font_download, 'High-Legibility Sans Typography (Geometric dyslexia-friendly font)'),
                _buildFeatureRow(Icons.tag, 'Heading Hierarchy Highlighter (Visually tags <h1>-<h6> tags)'),
                _buildFeatureRow(Icons.format_align_left, 'Force Left Alignment (Eliminates cognitive tracking barriers)'),
                _buildFeatureRow(Icons.format_underlined, 'Force Link Underlines (Guarantees visible interactive links)'),
                _buildFeatureRow(Icons.format_line_spacing, 'Expanded Letter & Line Spacing (Enhances reading comprehension)'),
                const SizedBox(height: 14),

                _buildCategoryHeader('4. Visual & Sensory Controls', Icons.palette_outlined),
                _buildFeatureRow(Icons.contrast, 'High-Contrast Color Inversion (1.3x boost for low vision & cataracts)'),
                _buildFeatureRow(Icons.filter_b_and_w, 'Full Grayscale Mode (Pure monochrome rendering)'),
                _buildFeatureRow(Icons.center_focus_strong, 'High-Visibility Focus Indicators (Crisp keyboard outline rings)'),
                _buildFeatureRow(Icons.motion_photos_off, 'Motion Suppression (prefers-reduced-motion compliance)'),
                _buildFeatureRow(Icons.hide_image_outlined, 'Hide Distracting Media (Suppresses images, videos, and canvases)'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrameworkTab(String key, String label, IconData icon) {
    final isSelected = _framework == key;
    return InkWell(
      onTap: () => setState(() => _framework = key),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.bgInput,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isSelected ? AppTheme.primary : AppTheme.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.primary : AppTheme.textBody,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlacementStep(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textWhite,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    color: AppTheme.textBody,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppTheme.textTitle,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechNote(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: AppTheme.success, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: AppTheme.textBody, fontSize: 12.5, height: 1.4),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(color: AppTheme.textWhite, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: desc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppTheme.textBody, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
