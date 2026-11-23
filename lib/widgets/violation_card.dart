import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_models.dart';
import '../theme/app_theme.dart';

class ViolationCard extends StatefulWidget {
  final Violation violation;

  const ViolationCard({super.key, required this.violation});

  @override
  State<ViolationCard> createState() => _ViolationCardState();
}

class _ViolationCardState extends State<ViolationCard> {
  bool _isExpanded = false;

  Color _getImpactColor(String impact) {
    switch (impact.toLowerCase()) {
      case 'critical':
        return AppTheme.error;
      case 'serious':
        return AppTheme.accentOrange;
      case 'moderate':
        return AppTheme.warning;
      case 'minor':
        return AppTheme.info;
      default:
        return AppTheme.textMuted;
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.violation;
    final impactColor = _getImpactColor(v.impact);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with impact badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: impactColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: impactColor.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        v.impact.toUpperCase(),
                        style: TextStyle(
                          color: impactColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        v.help,
                        style: const TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Description
                Text(
                  v.description,
                  style: const TextStyle(
                    color: AppTheme.textBody,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                // Meta row: affected count + learn more
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${v.nodes.length} affected element(s)',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (v.helpUrl.isNotEmpty)
                      InkWell(
                        onTap: () => _launchUrl(v.helpUrl),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Learn more',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward, size: 12, color: AppTheme.primary),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Collapsible Target Selectors
          if (v.nodes.isNotEmpty) ...[
            const Divider(color: AppTheme.border, height: 1),
            InkWell(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _isExpanded
                            ? 'Hide target selector(s)'
                            : 'Inspect ${v.nodes.length} target selector(s)',
                        style: const TextStyle(
                          color: AppTheme.textBody,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded)
              Container(
                color: AppTheme.bgInput,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: v.nodes.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final node = entry.value;
                    return Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(top: idx == 0 ? 0 : 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.bgDark,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (node.target.isNotEmpty)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SelectableText(
                                node.target,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: AppTheme.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (node.failureSummary.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              node.failureSummary,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textBody,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],

          // Tags row
          if (v.tags.isNotEmpty) ...[
            const Divider(color: AppTheme.border, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: v.tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.bgInput,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
