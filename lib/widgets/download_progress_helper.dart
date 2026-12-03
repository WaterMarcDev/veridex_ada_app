import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_provider.dart';
import '../services/report_download_service.dart';
import '../theme/app_theme.dart';

class DownloadProgressHelper {
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static Future<void> downloadReport({
    required BuildContext context,
    required String scanId,
    required String extension, // 'pdf' or 'csv'
  }) async {
    final scanProvider = context.read<ScanProvider>();
    final authProvider = context.read<AuthProvider>();

    final url = extension == 'pdf'
        ? scanProvider.getPdfDownloadUrl(scanId)
        : scanProvider.getCsvDownloadUrl(scanId);

    final progressNotifier = ValueNotifier<DownloadProgress>(
      DownloadProgress(stage: DownloadStage.generating, receivedBytes: 0),
    );

    bool dialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: AppTheme.bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppTheme.border),
            ),
            title: Text(
              extension == 'pdf' ? 'Generating PDF Audit Report' : 'Exporting CSV Report',
              style: AppTheme.displaySerif(fontSize: 22),
            ),
            content: ValueListenableBuilder<DownloadProgress>(
              valueListenable: progressNotifier,
              builder: (_, progress, _) {
                final stageLabel = switch (progress.stage) {
                  DownloadStage.generating => 'Rendering document on server...',
                  DownloadStage.downloading => progress.percent != null
                      ? 'Downloading ${progress.percent}% (${_formatBytes(progress.receivedBytes)} / ${_formatBytes(progress.totalBytes!)})'
                      : 'Downloading (${_formatBytes(progress.receivedBytes)})...',
                  DownloadStage.complete => '100% Complete (${_formatBytes(progress.receivedBytes)})',
                };

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stageLabel,
                      style: AppTheme.mono(fontSize: 12, color: AppTheme.textBody),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress.stage == DownloadStage.generating
                            ? null
                            : progress.fraction,
                        minHeight: 6,
                        backgroundColor: AppTheme.bgInput,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ).then((_) => dialogOpen = false);

    final result = await ReportDownloadService.downloadAndOpenReport(
      url: url,
      scanId: scanId,
      extension: extension,
      headers: authProvider.authHeaders,
      onProgress: (p) {
        progressNotifier.value = p;
      },
    );

    if (dialogOpen && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    progressNotifier.dispose();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (result.success && result.filePath != null) {
      final label = extension.toUpperCase();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label downloaded: ${result.fileName}'),
          action: SnackBarAction(
            label: 'Share / Save',
            textColor: AppTheme.accent,
            onPressed: () {
              ReportDownloadService.shareFile(
                result.filePath!,
                mimeType: extension == 'pdf' ? 'application/pdf' : 'text/csv',
                subject: 'VeriDex ADA $label Audit Report',
              );
            },
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not download ${extension.toUpperCase()}: ${result.error ?? "Failed"}'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }
}
