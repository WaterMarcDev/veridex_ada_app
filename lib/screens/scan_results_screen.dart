import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/scan_provider.dart';
import '../services/report_download_service.dart';
import '../theme/app_theme.dart';
import '../widgets/score_circle.dart';
import '../widgets/status_badge.dart';
import '../widgets/violation_card.dart';

class ScanResultsScreen extends StatefulWidget {
  final String? scanId;
  final VoidCallback onStartNewScan;

  const ScanResultsScreen({
    super.key,
    this.scanId,
    required this.onStartNewScan,
  });

  @override
  State<ScanResultsScreen> createState() => _ScanResultsScreenState();
}

class _ScanResultsScreenState extends State<ScanResultsScreen> {
  String _impactFilter = 'all';

  @override
  void initState() {
    super.initState();
    if (widget.scanId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ScanProvider>().loadScanDetails(widget.scanId!);
      });
    }
  }

  @override
  void didUpdateWidget(covariant ScanResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scanId != null && widget.scanId != oldWidget.scanId) {
      context.read<ScanProvider>().loadScanDetails(widget.scanId!);
    }
  }

  Future<void> _downloadPdf(String scanId) async {
    final provider = context.read<ScanProvider>();
    final pdfUrl = provider.getPdfDownloadUrl(scanId);

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 12),
              Expanded(child: Text('Generating & downloading PDF report...')),
            ],
          ),
          duration: Duration(seconds: 40),
        ),
      );
    }

    final result = await ReportDownloadService.downloadAndOpenReport(
      url: pdfUrl,
      scanId: scanId,
      extension: 'pdf',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (result.success && result.filePath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF downloaded: ${result.fileName}'),
          action: SnackBarAction(
            label: 'Share / Save',
            textColor: AppTheme.accentOrange,
            onPressed: () {
              ReportDownloadService.shareFile(
                result.filePath!,
                mimeType: 'application/pdf',
                subject: 'VeriDex ADA PDF Audit Report',
              );
            },
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } else {
      // Fallback: Attempt external browser launch
      final uri = Uri.tryParse(pdfUrl);
      if (uri != null) {
        try {
          final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (launched) return;
        } catch (_) {}
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not download PDF: ${result.error ?? "Failed to fetch"}'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _downloadCsv(String scanId) async {
    final provider = context.read<ScanProvider>();
    final csvUrl = provider.getCsvDownloadUrl(scanId);

    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 12),
              Expanded(child: Text('Downloading structured CSV report...')),
            ],
          ),
          duration: Duration(seconds: 30),
        ),
      );
    }

    final result = await ReportDownloadService.downloadAndOpenReport(
      url: csvUrl,
      scanId: scanId,
      extension: 'csv',
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (result.success && result.filePath != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CSV downloaded: ${result.fileName}'),
          action: SnackBarAction(
            label: 'Share / Save',
            textColor: AppTheme.accentOrange,
            onPressed: () {
              ReportDownloadService.shareFile(
                result.filePath!,
                mimeType: 'text/csv',
                subject: 'VeriDex ADA CSV Audit Report',
              );
            },
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } else {
      // Fallback: Attempt external browser launch
      final uri = Uri.tryParse(csvUrl);
      if (uri != null) {
        try {
          final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (launched) return;
        } catch (_) {}
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not download CSV: ${result.error ?? "Failed to fetch"}'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  String _formatStandard(String std) {
    switch (std.toLowerCase()) {
      case 'wcag21aa':
        return 'WCAG 2.1 Level AA';
      case 'wcag22aa':
        return 'WCAG 2.2 Level AA';
      case 'section508':
        return 'Section 508';
      case 'wcag2aa':
        return 'WCAG 2.0 Level AA';
      case 'all':
      default:
        return 'All Standards (Full)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScanProvider>();
    final scan = provider.activeScan;
    final isLoading = provider.isLoading;

    if (isLoading && scan == null) {
      return const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppTheme.primary),
              SizedBox(height: 16),
              Text('Loading scan results...', style: TextStyle(color: AppTheme.textBody)),
            ],
          ),
        ),
      );
    }

    if (scan == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 54, color: AppTheme.textMuted),
              const SizedBox(height: 16),
              const Text(
                'No Audit Selected',
                style: TextStyle(
                  color: AppTheme.textTitle,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select an audit from History or launch a new accessibility audit.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textBody, fontSize: 13),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: widget.onStartNewScan,
                icon: const Icon(Icons.bolt, size: 18),
                label: const Text('Start New Audit'),
              ),
            ],
          ),
        ),
      );
    }

    // Filter violations
    final violations = scan.result?.violations ?? [];
    final filteredViolations = _impactFilter == 'all'
        ? violations
        : violations.where((v) => v.impact.toLowerCase() == _impactFilter.toLowerCase()).toList();

    final isMultiPage = scan.result?.isMultiPage ?? false;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Responsive Header Section
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Accessibility Audit Results',
                            style: TextStyle(
                              color: AppTheme.textTitle,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: scan.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      scan.url,
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _formatStandard(scan.standard),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (scan.isCompleted && scan.result != null) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _downloadPdf(scan.id),
                              icon: const Icon(Icons.picture_as_pdf, size: 16),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Download PDF'),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _downloadCsv(scan.id),
                              icon: const Icon(Icons.table_chart, size: 16),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Download CSV'),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              }

              // Desktop / Tablet side-by-side header
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Accessibility Audit Results',
                          style: TextStyle(
                            color: AppTheme.textTitle,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          scan.url,
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            _formatStandard(scan.standard),
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusBadge(status: scan.status),
                      if (scan.isCompleted && scan.result != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _downloadPdf(scan.id),
                              icon: const Icon(Icons.picture_as_pdf, size: 16),
                              label: const Text('Download PDF Report'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => _downloadCsv(scan.id),
                              icon: const Icon(Icons.table_chart, size: 16),
                              label: const Text('Download CSV'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // In-Progress Live Polling Banner
          if (scan.isPending || scan.isScanning) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.warning),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scan.isPending ? 'Audit Queued in Scanning Engine...' : 'Crawling and Auditing Target...',
                          style: const TextStyle(
                            color: AppTheme.textTitle,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Evaluating WCAG 2.1 Level A/AA heuristics with Chromium Playwright & axe-core. Results update automatically.',
                          style: TextStyle(color: AppTheme.textBody, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Failed Banner
          if (scan.isFailed) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.error.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.error_outline, color: AppTheme.error, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'Audit Failed',
                        style: TextStyle(
                          color: AppTheme.error,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scan.error ?? 'Unknown error occurred while scanning target.',
                    style: const TextStyle(color: AppTheme.textBody, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: widget.onStartNewScan,
                    child: const Text('Try Another Audit'),
                  ),
                ],
              ),
            ),
          ],

          // Results Presentation (When completed)
          if (scan.result != null) ...[
            // Responsive Score Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isNarrow = constraints.maxWidth < 420;

                  if (isNarrow) {
                    return Column(
                      children: [
                        ScoreCircle(
                          score: scan.result!.score,
                          label: isMultiPage ? 'Avg Score' : 'Score',
                          size: 96,
                        ),
                        const SizedBox(height: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (isMultiPage) ...[
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.35)),
                                    ),
                                    child: const Text(
                                      'Site-Wide Crawl',
                                      style: TextStyle(
                                        color: AppTheme.primary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${scan.result!.scannedPages.length} Pages Audited',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              AppTheme.getScoreDescription(scan.result!.score),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppTheme.textTitle,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isMultiPage
                                  ? 'Score represents the aggregate weighted average across all crawled internal pages.'
                                  : 'This score is a heuristic indicator, not an official WCAG/ADA compliance certificate.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5, height: 1.35),
                            ),
                          ],
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      ScoreCircle(
                        score: scan.result!.score,
                        label: isMultiPage ? 'Avg Score' : 'Score',
                        size: 100,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isMultiPage) ...[
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.35)),
                                    ),
                                    child: const Text(
                                      'Site-Wide Crawl',
                                      style: TextStyle(
                                        color: AppTheme.primary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${scan.result!.scannedPages.length} Pages Audited',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              AppTheme.getScoreDescription(scan.result!.score),
                              style: const TextStyle(
                                color: AppTheme.textTitle,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isMultiPage
                                  ? 'Score represents the aggregate weighted average across all crawled internal pages.'
                                  : 'This score is a heuristic indicator, not an official WCAG/ADA compliance certificate.',
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Summary Stats Grid (Violations, Passes, Incomplete)
            Row(
              children: [
                Expanded(
                  child: _buildMetricTile(
                    label: 'Violations',
                    value: '${scan.result!.violationCount}',
                    color: AppTheme.error,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Passes',
                    value: '${scan.result!.passCount}',
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricTile(
                    label: 'Incomplete',
                    value: '${scan.result!.incompleteCount}',
                    color: AppTheme.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Multi-Page Breakdown Table (if multi-page crawl)
            if (isMultiPage && scan.result!.scannedPages.isNotEmpty) ...[
              Container(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Scanned Pages Breakdown',
                                style: TextStyle(
                                  color: AppTheme.textTitle,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Accessibility health and score for each crawled page route',
                                style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.bgInput,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Text(
                            '${scan.result!.scannedPages.length} Pages',
                            style: const TextStyle(color: AppTheme.textBody, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Pages List
                    Column(
                      children: scan.result!.scannedPages.map((page) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.bgInput,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          page.title.isNotEmpty ? page.title : 'Untitled Page',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppTheme.textTitle,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          page.url,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppTheme.textMuted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Score badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.getScoreColor(page.score).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${page.score}',
                                      style: TextStyle(
                                        color: AppTheme.getScoreColor(page.score),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.error.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${page.violationCount} Violations',
                                      style: const TextStyle(
                                        color: AppTheme.error,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.success.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${page.passCount} Passes',
                                      style: const TextStyle(
                                        color: AppTheme.success,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${page.scanDurationSeconds.toStringAsFixed(1)}s duration',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],

            // Violations Section with Impact Filter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Violations (${filteredViolations.length})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textTitle,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Filter Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.bgInput,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _impactFilter,
                      dropdownColor: AppTheme.bgCard,
                      style: const TextStyle(color: AppTheme.textBody, fontSize: 12),
                      items: const [
                        DropdownMenuItem(value: 'all', child: Text('All Impacts')),
                        DropdownMenuItem(value: 'critical', child: Text('Critical')),
                        DropdownMenuItem(value: 'serious', child: Text('Serious')),
                        DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                        DropdownMenuItem(value: 'minor', child: Text('Minor')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _impactFilter = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (filteredViolations.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Text(
                  'No violations matching selected filter.',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
              )
            else
              Column(
                children: filteredViolations.map((v) => ViolationCard(violation: v)).toList(),
              ),
            const SizedBox(height: 28),

            // Scan Metadata
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Scan Metadata',
                    style: TextStyle(
                      color: AppTheme.textTitle,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMetadataRow('Page Title:', scan.result!.metadata.title),
                  _buildMetadataRow('Scanned URL:', scan.result!.metadata.url),
                  _buildMetadataRow('Audit Duration:', '${scan.result!.scanDurationSeconds}s'),
                  _buildMetadataRow('Scoring Version:', scan.result!.scoringVersion),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              key,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(color: AppTheme.textBody, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
