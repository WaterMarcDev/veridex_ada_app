import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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
  /// Downloads a report from the provided [url] directly over HTTP,
  /// saves it to the local app documents/cache directory, and opens it
  /// using the system's default viewer.
  static Future<DownloadResult> downloadAndOpenReport({
    required String url,
    required String scanId,
    required String extension, // 'pdf' or 'csv'
    String? customFileName,
  }) async {
    try {
      final uri = Uri.parse(url);
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 45));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return DownloadResult(
          success: false,
          error: 'Server returned HTTP ${response.statusCode} while generating report',
        );
      }

      if (response.bodyBytes.isEmpty) {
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
      await file.writeAsBytes(response.bodyBytes, flush: true);

      // Attempt to open file with device's viewer app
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
    }
  }

  /// Opens the native system share sheet allowing the user to share the report file
  /// to WhatsApp, Gmail, Google Drive, or save to files.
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
