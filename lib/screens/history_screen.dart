import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scan_models.dart';
import '../providers/scan_provider.dart';
import '../services/report_download_service.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class HistoryScreen extends StatefulWidget {
  final Function(String scanId) onViewReport;
  final VoidCallback onStartNewAudit;

  const HistoryScreen({
    super.key,
    required this.onViewReport,
    required this.onStartNewAudit,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
              Expanded(child: Text('Downloading CSV backlog report...')),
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
        return 'WCAG 2.1 AA';
      case 'wcag22aa':
        return 'WCAG 2.2 AA';
      case 'section508':
        return 'Sec 508';
      case 'wcag2aa':
        return 'WCAG 2.0 AA';
      case 'all':
      default:
        return 'Full Audit';
    }
  }

  Future<void> _confirmDelete(String scanId, String url) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Delete Scan Record?', style: TextStyle(color: AppTheme.textTitle)),
        content: SingleChildScrollView(
          child: Text(
            'Are you sure you want to permanently delete the audit record for $url?',
            style: const TextStyle(color: AppTheme.textBody),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      final success = await context.read<ScanProvider>().deleteScan(scanId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan record deleted')),
        );
      }
    }
  }

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Delete All Audit Records?', style: TextStyle(color: AppTheme.textTitle)),
        content: const SingleChildScrollView(
          child: Text(
            'This action will permanently delete all stored accessibility scan records from the server repository.',
            style: TextStyle(color: AppTheme.textBody),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      final success = await context.read<ScanProvider>().deleteAllScans();
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All scan records deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScanProvider>();
    final allScans = provider.scans;

    final filteredScans = _searchQuery.isEmpty
        ? allScans
        : allScans.where((s) => s.url.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return RefreshIndicator(
      color: AppTheme.primary,
      backgroundColor: AppTheme.bgCard,
      onRefresh: () => provider.loadAllScans(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Responsive Header
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 550;

                if (isMobile) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Text(
                          'AUDIT LOG',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Scan History',
                        style: TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (allScans.isNotEmpty)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                side: const BorderSide(color: AppTheme.error, width: 1),
                              ),
                              onPressed: _confirmDeleteAll,
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Delete All'),
                            ),
                          ElevatedButton.icon(
                            onPressed: widget.onStartNewAudit,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('New Audit'),
                          ),
                        ],
                      ),
                    ],
                  );
                }

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                          ),
                          child: const Text(
                            'AUDIT LOG',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Scan History',
                          style: TextStyle(
                            color: AppTheme.textTitle,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      children: [
                        if (allScans.isNotEmpty)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.error,
                              side: const BorderSide(color: AppTheme.error, width: 1),
                            ),
                            onPressed: _confirmDeleteAll,
                            icon: const Icon(Icons.delete_outline, size: 16),
                            label: const Text('Delete All'),
                          ),
                        ElevatedButton.icon(
                          onPressed: widget.onStartNewAudit,
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('New Audit'),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Search Bar (if more than 3 scans)
            if (allScans.length > 3) ...[
              TextField(
                controller: _searchController,
                style: const TextStyle(color: AppTheme.textWhite, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Filter scans by URL or domain...',
                  prefixIcon: const Icon(Icons.search, size: 18, color: AppTheme.textMuted),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16, color: AppTheme.textMuted),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
              ),
              const SizedBox(height: 20),
            ],

            // Scan List or Empty State
            if (provider.isLoading && allScans.isEmpty) ...[
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: AppTheme.primary),
                ),
              ),
            ] else if (allScans.isEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgInput,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Icon(Icons.history, size: 36, color: AppTheme.primary),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Audits Performed Yet',
                      style: TextStyle(
                        color: AppTheme.textTitle,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Run your first automated accessibility audit to track compliance and scores here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: widget.onStartNewAudit,
                      icon: const Icon(Icons.bolt, size: 18),
                      label: const Text('Start First Audit'),
                    ),
                  ],
                ),
              ),
            ] else if (filteredScans.isEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Text(
                  'No scans match "$_searchQuery"',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
              ),
            ] else ...[
              Column(
                children: filteredScans.map((scan) => _buildScanCard(context, scan)).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScanCard(BuildContext context, ScanResponse scan) {
    final dateFormat = DateFormat('MMM d, yyyy · h:mm a');
    final formattedDate = dateFormat.format(scan.createdAt.toLocal());
    final hasResult = scan.result != null;
    final score = scan.result?.score ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: URL, status badge, date
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => widget.onViewReport(scan.id),
                      child: Text(
                        scan.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textTitle,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formattedDate,
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _formatStandard(scan.standard),
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: scan.status),
            ],
          ),
          const SizedBox(height: 14),

          // Middle: Score badge & metrics in responsive Wrap
          if (hasResult) ...[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.getScoreColor(score).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.getScoreColor(score).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$score',
                        style: TextStyle(
                          color: AppTheme.getScoreColor(score),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'SCORE',
                        style: TextStyle(
                          color: AppTheme.getScoreColor(score),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildDetailDot(
                  color: AppTheme.error,
                  text: '${scan.result!.violationCount} violations',
                ),
                _buildDetailDot(
                  color: AppTheme.success,
                  text: '${scan.result!.passCount} passes',
                ),
                if (scan.result!.incompleteCount > 0)
                  _buildDetailDot(
                    color: AppTheme.warning,
                    text: '${scan.result!.incompleteCount} incomplete',
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          if (scan.isFailed && scan.error != null) ...[
            Text(
              'Error: ${scan.error}',
              style: const TextStyle(color: AppTheme.error, fontSize: 12),
            ),
            const SizedBox(height: 12),
          ],

          // Bottom Actions: Wrap to prevent any horizontal overflow on small screens
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (scan.isCompleted) ...[
                  OutlinedButton.icon(
                    onPressed: () => _downloadPdf(scan.id),
                    icon: const Icon(Icons.picture_as_pdf, size: 14),
                    label: const Text('PDF'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _downloadCsv(scan.id),
                    icon: const Icon(Icons.table_chart, size: 14),
                    label: const Text('CSV'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => widget.onViewReport(scan.id),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('View Report'),
                  ),
                ],
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.error),
                  tooltip: 'Delete scan',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => _confirmDelete(scan.id, scan.url),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailDot({required Color color, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(color: AppTheme.textBody, fontSize: 12),
        ),
      ],
    );
  }
}
