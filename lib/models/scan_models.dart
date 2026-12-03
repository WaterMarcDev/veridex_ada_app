class ScanRequest {
  final String url;
  final int maxPages;
  final String standard;

  ScanRequest({
    required this.url,
    this.maxPages = 1,
    this.standard = 'all',
  });

  Map<String, dynamic> toJson() => {
        'url': url,
        'maxPages': maxPages,
        'standard': standard,
      };
}

class ScanProgressModel {
  final String stage;
  final String message;
  final int percent;
  final int pagesCompleted;
  final int pagesDiscovered;
  final int maxPages;
  final String? currentUrl;

  ScanProgressModel({
    required this.stage,
    required this.message,
    required this.percent,
    required this.pagesCompleted,
    required this.pagesDiscovered,
    required this.maxPages,
    this.currentUrl,
  });

  factory ScanProgressModel.fromJson(Map<String, dynamic> json) {
    return ScanProgressModel(
      stage: json['stage'] as String? ?? 'scanning',
      message: json['message'] as String? ?? 'Auditing...',
      percent: (json['percent'] as num?)?.toInt() ?? 0,
      pagesCompleted: (json['pagesCompleted'] as num?)?.toInt() ?? 0,
      pagesDiscovered: (json['pagesDiscovered'] as num?)?.toInt() ?? 0,
      maxPages: (json['maxPages'] as num?)?.toInt() ?? 1,
      currentUrl: json['currentUrl'] as String?,
    );
  }
}

class ScanResponse {
  final String id;
  final String status;
  final String url;
  final String standard;
  final DateTime createdAt;
  final DateTime? completedAt;
  final ScanResult? result;
  final String? error;
  final ScanProgressModel? progress;

  ScanResponse({
    required this.id,
    required this.status,
    required this.url,
    this.standard = 'all',
    required this.createdAt,
    this.completedAt,
    this.result,
    this.error,
    this.progress,
  });

  bool get isCompleted => status == 'completed';
  bool get isScanning => status == 'scanning';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  factory ScanResponse.fromJson(Map<String, dynamic> json) {
    return ScanResponse(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      url: json['url'] as String? ?? '',
      standard: json['standard'] as String? ?? 'all',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      result: json['result'] != null
          ? ScanResult.fromJson(json['result'] as Map<String, dynamic>)
          : null,
      error: json['error'] as String?,
      progress: json['progress'] is Map<String, dynamic>
          ? ScanProgressModel.fromJson(json['progress'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ScanResult {
  final int score;
  final String scoringVersion;
  final int violationCount;
  final int passCount;
  final int incompleteCount;
  final List<Violation> violations;
  final List<Pass> passes;
  final List<Incomplete> incomplete;
  final PageMetadata metadata;
  final double scanDurationSeconds;
  final List<PageScanSummary> scannedPages;

  ScanResult({
    required this.score,
    required this.scoringVersion,
    required this.violationCount,
    required this.passCount,
    required this.incompleteCount,
    required this.violations,
    required this.passes,
    required this.incomplete,
    required this.metadata,
    required this.scanDurationSeconds,
    this.scannedPages = const [],
  });

  bool get isMultiPage => scannedPages.length > 1;

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      score: (json['score'] as num?)?.toInt() ?? 0,
      scoringVersion: json['scoringVersion'] as String? ?? '1.0.0',
      violationCount: (json['violationCount'] as num?)?.toInt() ?? 0,
      passCount: (json['passCount'] as num?)?.toInt() ?? 0,
      incompleteCount: (json['incompleteCount'] as num?)?.toInt() ?? 0,
      violations: (json['violations'] as List<dynamic>?)
              ?.map((v) => Violation.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [],
      passes: (json['passes'] as List<dynamic>?)
              ?.map((p) => Pass.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      incomplete: (json['incomplete'] as List<dynamic>?)
              ?.map((i) => Incomplete.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      metadata: json['metadata'] != null
          ? PageMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
          : PageMetadata(title: '', url: '', scannedAt: DateTime.now()),
      scanDurationSeconds:
          (json['scanDurationSeconds'] as num?)?.toDouble() ?? 0.0,
      scannedPages: (json['scannedPages'] as List<dynamic>?)
              ?.map((p) => PageScanSummary.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class PageScanSummary {
  final String url;
  final String title;
  final int score;
  final int violationCount;
  final int passCount;
  final double scanDurationSeconds;

  PageScanSummary({
    required this.url,
    required this.title,
    required this.score,
    required this.violationCount,
    required this.passCount,
    required this.scanDurationSeconds,
  });

  factory PageScanSummary.fromJson(Map<String, dynamic> json) {
    return PageScanSummary(
      url: json['url'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Page',
      score: (json['score'] as num?)?.toInt() ?? 0,
      violationCount: (json['violationCount'] as num?)?.toInt() ?? 0,
      passCount: (json['passCount'] as num?)?.toInt() ?? 0,
      scanDurationSeconds:
          (json['scanDurationSeconds'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Violation {
  final String id;
  final String impact;
  final String description;
  final String help;
  final String helpUrl;
  final List<String> tags;
  final List<ViolationNode> nodes;

  Violation({
    required this.id,
    required this.impact,
    required this.description,
    required this.help,
    required this.helpUrl,
    required this.tags,
    required this.nodes,
  });

  factory Violation.fromJson(Map<String, dynamic> json) {
    return Violation(
      id: json['id'] as String? ?? '',
      impact: json['impact'] as String? ?? 'minor',
      description: json['description'] as String? ?? '',
      help: json['help'] as String? ?? '',
      helpUrl: json['helpUrl'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((t) => t.toString())
              .toList() ??
          [],
      nodes: (json['nodes'] as List<dynamic>?)
              ?.map((n) => ViolationNode.fromJson(n as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class ViolationNode {
  final String html;
  final String target;
  final String failureSummary;

  ViolationNode({
    required this.html,
    required this.target,
    required this.failureSummary,
  });

  factory ViolationNode.fromJson(Map<String, dynamic> json) {
    dynamic targetRaw = json['target'];
    String targetStr = '';
    if (targetRaw is List) {
      targetStr = targetRaw.join(', ');
    } else if (targetRaw != null) {
      targetStr = targetRaw.toString();
    }

    return ViolationNode(
      html: json['html'] as String? ?? '',
      target: targetStr,
      failureSummary: json['failureSummary'] as String? ?? '',
    );
  }
}

class Pass {
  final String id;
  final String description;
  final String help;
  final int nodeCount;

  Pass({
    required this.id,
    required this.description,
    required this.help,
    required this.nodeCount,
  });

  factory Pass.fromJson(Map<String, dynamic> json) {
    return Pass(
      id: json['id'] as String? ?? '',
      description: json['description'] as String? ?? '',
      help: json['help'] as String? ?? '',
      nodeCount: (json['nodeCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class Incomplete {
  final String id;
  final String impact;
  final String description;
  final String help;
  final int nodeCount;

  Incomplete({
    required this.id,
    required this.impact,
    required this.description,
    required this.help,
    required this.nodeCount,
  });

  factory Incomplete.fromJson(Map<String, dynamic> json) {
    return Incomplete(
      id: json['id'] as String? ?? '',
      impact: json['impact'] as String? ?? 'unknown',
      description: json['description'] as String? ?? '',
      help: json['help'] as String? ?? '',
      nodeCount: (json['nodeCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class PageMetadata {
  final String title;
  final String url;
  final DateTime scannedAt;

  PageMetadata({
    required this.title,
    required this.url,
    required this.scannedAt,
  });

  factory PageMetadata.fromJson(Map<String, dynamic> json) {
    return PageMetadata(
      title: json['title'] as String? ?? 'Untitled',
      url: json['url'] as String? ?? '',
      scannedAt: json['scannedAt'] != null
          ? DateTime.tryParse(json['scannedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class HealthResponse {
  final String status;
  final String timestamp;
  final String version;

  HealthResponse({
    required this.status,
    required this.timestamp,
    required this.version,
  });

  factory HealthResponse.fromJson(Map<String, dynamic> json) {
    return HealthResponse(
      status: json['status'] as String? ?? 'unknown',
      timestamp: json['timestamp'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
    );
  }
}

