import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/widget_provider.dart';
import '../theme/app_theme.dart';

class RemediationPreview extends StatefulWidget {
  const RemediationPreview({super.key});

  @override
  State<RemediationPreview> createState() => _RemediationPreviewState();
}

class _RemediationPreviewState extends State<RemediationPreview> {
  int _activeTab = 0; // 0: Profiles, 1: Reading Tools, 2: Typography, 3: Visual & Sensory

  @override
  Widget build(BuildContext context) {
    final wp = context.watch<WidgetProvider>();

    // Calculate dynamic font scaling (-20% to +50%)
    final double scaleMultiplier = 1.0 + (wp.textSize * 0.1);

    Widget content = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: wp.highContrast ? Colors.black : AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: wp.highlightFocus ? AppTheme.accentOrange : AppTheme.border,
          width: wp.highlightFocus ? 2.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Active Profile Badge and Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'LIVE ACCESSIBILITY PREVIEW',
                      style: TextStyle(
                        fontSize: 10 * scaleMultiplier,
                        fontWeight: FontWeight.w800,
                        letterSpacing: wp.textSpacing ? 2.0 : 1.1,
                        color: wp.highContrast ? Colors.white : AppTheme.primary,
                      ),
                    ),
                    if (wp.activeProfile != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          wp.activeProfile!.toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => context.read<WidgetProvider>().reset(),
                icon: const Icon(Icons.refresh, size: 16),
                tooltip: 'Reset All Accommodations',
                color: AppTheme.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Heading with optional H1 Hierarchy Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (wp.highlightHeadings) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Text(
                    'H1',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
              Expanded(
                child: Text(
                  'Experience Instant ADA Remediation',
                  textAlign: wp.alignLeft ? TextAlign.left : TextAlign.start,
                  style: TextStyle(
                    fontSize: 17 * scaleMultiplier,
                    fontWeight: FontWeight.w800,
                    fontFamily: wp.readableFont ? 'sans-serif' : null,
                    height: wp.textSpacing ? 1.6 : 1.25,
                    letterSpacing: wp.textSpacing ? 1.2 : -0.3,
                    color: wp.highContrast ? Colors.white : AppTheme.textTitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Body text with Reading Mask spotlight or TTS highlight
          Container(
            padding: wp.readingMask ? const EdgeInsets.all(8) : EdgeInsets.zero,
            decoration: wp.readingMask
                ? BoxDecoration(
                    color: wp.highContrast
                        ? const Color(0xFF1E293B)
                        : AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                  )
                : null,
            child: Text(
              wp.readingActive
                  ? '▶ [Reading Aloud @ ${wp.speechRate}x]: This interactive sandbox demonstrates the exact 18+ accessibility accommodations deployed by veridex-ada.js on client websites.'
                  : 'This interactive sandbox demonstrates the exact 18+ accessibility accommodations deployed by veridex-ada.js on client websites.',
              textAlign: wp.alignLeft ? TextAlign.left : TextAlign.start,
              style: TextStyle(
                fontSize: 12.5 * scaleMultiplier,
                fontFamily: wp.readableFont ? 'sans-serif' : null,
                height: wp.textSpacing ? 1.7 : 1.45,
                letterSpacing: wp.textSpacing ? 1.0 : 0,
                color: wp.highContrast ? const Color(0xFFE2E8F0) : AppTheme.textBody,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Image simulation (hidden if hideImages is true)
          if (!wp.hideImages) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: wp.highContrast ? const Color(0xFF1E293B) : AppTheme.bgDark,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image_outlined, size: 16, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Informational Media (alt="Compliance Score Graph")',
                      style: TextStyle(
                        fontSize: 11 * scaleMultiplier,
                        color: wp.highContrast ? Colors.white : AppTheme.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.borderSubtle,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '[Media Suppressed by Accessibility Profile]',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Hyperlink Demo
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Text(
                'Hyperlink Demo: ',
                style: TextStyle(
                  fontSize: 12 * scaleMultiplier,
                  color: wp.highContrast ? Colors.white : AppTheme.textMuted,
                ),
              ),
              Text(
                'WCAG 2.1 & 2.2 Compliance Guide',
                style: TextStyle(
                  fontSize: 12 * scaleMultiplier,
                  color: wp.highContrast ? const Color(0xFFFFCC00) : AppTheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: wp.underlineLinks ? TextDecoration.underline : TextDecoration.none,
                  decorationColor: wp.highContrast ? const Color(0xFFFFCC00) : AppTheme.primary,
                  decorationThickness: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Category Selector Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryTab(0, 'Profiles', Icons.account_circle_outlined),
                _buildCategoryTab(1, 'Reading Tools', Icons.record_voice_over),
                _buildCategoryTab(2, 'Typography', Icons.text_fields),
                _buildCategoryTab(3, 'Visual & Sensory', Icons.palette_outlined),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tab Content
          if (_activeTab == 0) _buildProfilesTab(wp),
          if (_activeTab == 1) _buildReadingTab(wp),
          if (_activeTab == 2) _buildTypographyTab(wp),
          if (_activeTab == 3) _buildVisualTab(wp),
        ],
      ),
    );

    // Apply Grayscale ColorFilter if enabled
    if (wp.grayscale) {
      const ColorFilter greyscaleFilter = ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0,      0,      0,      1, 0,
      ]);
      content = ColorFiltered(colorFilter: greyscaleFilter, child: content);
    }

    return content;
  }

  Widget _buildCategoryTab(int index, String label, IconData icon) {
    final isSelected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppTheme.primary : Colors.transparent,
              width: 2.0,
            ),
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
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppTheme.primary : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilesTab(WidgetProvider wp) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildToggleChip(
          label: '⚡ Seizure Safe',
          isActive: wp.activeProfile == 'seizure-safe',
          icon: Icons.flash_off,
          onTap: () => context.read<WidgetProvider>().applyProfile('seizure-safe'),
        ),
        _buildToggleChip(
          label: '👁 Vision Impaired',
          isActive: wp.activeProfile == 'vision-impaired',
          icon: Icons.visibility,
          onTap: () => context.read<WidgetProvider>().applyProfile('vision-impaired'),
        ),
        _buildToggleChip(
          label: '🧠 ADHD Friendly',
          isActive: wp.activeProfile == 'adhd-friendly',
          icon: Icons.psychology,
          onTap: () => context.read<WidgetProvider>().applyProfile('adhd-friendly'),
        ),
        _buildToggleChip(
          label: '📖 Cognitive & Dyslexia',
          isActive: wp.activeProfile == 'cognitive-dyslexia',
          icon: Icons.menu_book,
          onTap: () => context.read<WidgetProvider>().applyProfile('cognitive-dyslexia'),
        ),
        _buildToggleChip(
          label: '🖐 Motor Skills',
          isActive: wp.activeProfile == 'motor-skills',
          icon: Icons.pan_tool,
          onTap: () => context.read<WidgetProvider>().applyProfile('motor-skills'),
        ),
      ],
    );
  }

  Widget _buildReadingTab(WidgetProvider wp) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildToggleChip(
          label: wp.readingActive ? 'Stop Voice Reader' : 'Voice Screen Reader (TTS)',
          isActive: wp.readingActive,
          icon: wp.readingActive ? Icons.stop : Icons.volume_up,
          onTap: () => context.read<WidgetProvider>().toggleTextReader(),
        ),
        if (wp.readingActive) ...[
          _buildRateChip(wp, 0.8),
          _buildRateChip(wp, 1.0),
          _buildRateChip(wp, 1.2),
          _buildRateChip(wp, 1.5),
        ],
        _buildToggleChip(
          label: 'Reading Mask / Ruler',
          isActive: wp.readingMask,
          icon: Icons.crop_landscape,
          onTap: () => context.read<WidgetProvider>().toggleReadingMask(),
        ),
        _buildToggleChip(
          label: 'Large Cursor',
          isActive: wp.bigCursor,
          icon: Icons.mouse,
          onTap: () => context.read<WidgetProvider>().toggleBigCursor(),
        ),
      ],
    );
  }

  Widget _buildRateChip(WidgetProvider wp, double rate) {
    final isSelected = wp.speechRate == rate;
    return InkWell(
      onTap: () => context.read<WidgetProvider>().setSpeechRate(rate),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accent : AppTheme.bgInput,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${rate}x',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.black : AppTheme.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildTypographyTab(WidgetProvider wp) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // Font Size Controls
        _buildControlChip(
          label: 'Font Size (${wp.textSize >= 0 ? "+${wp.textSize}" : wp.textSize})',
          isActive: wp.textSize != 0,
          icon: Icons.format_size,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => context.read<WidgetProvider>().decreaseTextSize(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(Icons.remove, size: 14, color: AppTheme.textBody),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => context.read<WidgetProvider>().increaseTextSize(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(Icons.add, size: 14, color: AppTheme.textBody),
                ),
              ),
            ],
          ),
        ),
        _buildToggleChip(
          label: 'Dyslexia Font',
          isActive: wp.readableFont,
          icon: Icons.font_download,
          onTap: () => context.read<WidgetProvider>().toggleReadableFont(),
        ),
        _buildToggleChip(
          label: 'Highlight Headings',
          isActive: wp.highlightHeadings,
          icon: Icons.tag,
          onTap: () => context.read<WidgetProvider>().toggleHighlightHeadings(),
        ),
        _buildToggleChip(
          label: 'Align Left',
          isActive: wp.alignLeft,
          icon: Icons.format_align_left,
          onTap: () => context.read<WidgetProvider>().toggleAlignLeft(),
        ),
        _buildToggleChip(
          label: 'Text Spacing',
          isActive: wp.textSpacing,
          icon: Icons.format_line_spacing,
          onTap: () => context.read<WidgetProvider>().toggleTextSpacing(),
        ),
        _buildToggleChip(
          label: 'Underline Links',
          isActive: wp.underlineLinks,
          icon: Icons.format_underlined,
          onTap: () => context.read<WidgetProvider>().toggleUnderlineLinks(),
        ),
      ],
    );
  }

  Widget _buildVisualTab(WidgetProvider wp) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildToggleChip(
          label: 'High Contrast',
          isActive: wp.highContrast,
          icon: Icons.contrast,
          onTap: () => context.read<WidgetProvider>().toggleHighContrast(),
        ),
        _buildToggleChip(
          label: 'Grayscale',
          isActive: wp.grayscale,
          icon: Icons.filter_b_and_w,
          onTap: () => context.read<WidgetProvider>().toggleGrayscale(),
        ),
        _buildToggleChip(
          label: 'Highlight Focus',
          isActive: wp.highlightFocus,
          icon: Icons.center_focus_strong,
          onTap: () => context.read<WidgetProvider>().toggleHighlightFocus(),
        ),
        _buildToggleChip(
          label: 'Reduce Motion',
          isActive: wp.reduceMotion,
          icon: Icons.motion_photos_off,
          onTap: () => context.read<WidgetProvider>().toggleReduceMotion(),
        ),
        _buildToggleChip(
          label: 'Hide Images',
          isActive: wp.hideImages,
          icon: Icons.hide_image_outlined,
          onTap: () => context.read<WidgetProvider>().toggleHideImages(),
        ),
      ],
    );
  }

  Widget _buildControlChip({
    required String label,
    required bool isActive,
    required IconData icon,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.bgInput,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isActive ? AppTheme.primary.withValues(alpha: 0.5) : AppTheme.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: isActive ? AppTheme.primary : AppTheme.textMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isActive ? AppTheme.textWhite : AppTheme.textBody,
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }

  Widget _buildToggleChip({
    required String label,
    required bool isActive,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary.withValues(alpha: 0.18) : AppTheme.bgInput,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isActive ? AppTheme.primary : AppTheme.border,
            width: isActive ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? AppTheme.primary : AppTheme.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isActive ? AppTheme.primary : AppTheme.textBody,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 4),
              const Icon(Icons.check, size: 12, color: AppTheme.primary),
            ],
          ],
        ),
      ),
    );
  }
}
