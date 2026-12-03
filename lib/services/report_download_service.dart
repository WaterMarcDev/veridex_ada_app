import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

enum DownloadStage { generating, downloading, complete }

class DownloadProgress {
  final DownloadStage stage;
  final int receivedBytes;
  final int? totalBytes;

  DownloadProgress({
    required this.stage,
    required this.receivedBytes,
    this.totalBytes,
  });

  double? get fraction {
    if (totalBytes == null || totalBytes! <= 0) return null;
    return (receivedBytes / totalBytes!).clamp(0.0, 1.0);
  }

  int? get percent {
    final f = fraction;
    return f != null ? (f * 100).round() : null;
  }
}

class DownloadResult {
  final bool success;
  final String? filePath;
  final String? fileName;
  final String? error;
  final bool opened;

  DownloadResult({
    required this.success,
    this.filePath,
    this.fileName,
    this.error,
    this.opened = false,
  });
}

class ReportDownloadService {
  /// Downloads a report from [url] with streaming progress updates,
  /// saves it locally, and opens it using the system viewer.
  static Future<DownloadResult> downloadAndOpenReport({
    required String url,
    required String scanId,
    required String extension, // 'pdf' or 'csv'
    Map<String, String>? headers,
    String? customFileName,
    void Function(DownloadProgress progress)? onProgress,
  }) async {
    final client = http.Client();
    try {
      onProgress?.call(DownloadProgress(
        stage: DownloadStage.generating,
        receivedBytes: 0,
      ));

      final uri = Uri.parse(url);
      final request = http.Request('GET', uri);
      if (headers != null) {
        request.headers.addAll(headers);
      }

      final streamedResponse = await client
          .send(request)
          .timeout(const Duration(seconds: 60));

      if (streamedResponse.statusCode < 200 || streamedResponse.statusCode >= 300) {
        return DownloadResult(
          success: false,
          error: 'Server returned HTTP ${streamedResponse.statusCode} while generating report',
        );
      }

      final totalBytes = streamedResponse.contentLength;
      final List<int> bytes = [];
      int received = 0;

      onProgress?.call(DownloadProgress(
        stage: DownloadStage.downloading,
        receivedBytes: 0,
        totalBytes: totalBytes,
      ));

      await for (final chunk in streamedResponse.stream) {
        bytes.addAll(chunk);
        received += chunk.length;
        onProgress?.call(DownloadProgress(
          stage: DownloadStage.downloading,
          receivedBytes: received,
          totalBytes: totalBytes,
        ));
      }

      if (bytes.isEmpty) {
        return DownloadResult(
          success: false,
          error: 'Received empty file from server',
        );
      }

      final shortId = scanId.length >= 8 ? scanId.substring(0, 8) : scanId;
      final fileName = customFileName ?? 'VeriDex_ADA_$shortId.$extension';

      Directory baseDir;
      try {
        baseDir = await getApplicationDocumentsDirectory();
      } catch (_) {
        baseDir = await getTemporaryDirectory();
      }

      final file = File('${baseDir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      onProgress?.call(DownloadProgress(
        stage: DownloadStage.complete,
        receivedBytes: bytes.length,
        totalBytes: bytes.length,
      ));

      bool opened = false;
      try {
        final result = await OpenFilex.open(file.path);
        opened = result.type == ResultType.done;
      } catch (e) {
        if (kDebugMode) {
          print('OpenFilex error: $e');
        }
      }

      return DownloadResult(
        success: true,
        filePath: file.path,
        fileName: fileName,
        opened: opened,
      );
    } catch (e) {
      return DownloadResult(
        success: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      client.close();
    }
  }

  /// Opens the native system share sheet allowing the user to share or save the report.
  static Future<void> shareFile(String filePath, {String? mimeType, String? subject}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath, mimeType: mimeType)],
          subject: subject ?? 'VeriDex ADA Accessibility Report',
          title: 'VeriDex ADA Report',
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Share error: $e');
      }
    }
  }
}
