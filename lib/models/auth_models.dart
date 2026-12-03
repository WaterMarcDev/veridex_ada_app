class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String widgetKey;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.widgetKey,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      widgetKey: json['widgetKey'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'widgetKey': widgetKey,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        if (lastLoginAt != null) 'lastLoginAt': lastLoginAt!.toIso8601String(),
      };
}

class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final UserModel user;

  AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ?? DateTime.now(),
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class WidgetSiteModel {
  final String id;
  final String userId;
  final String? userEmail;
  final String siteKey;
  final String hostname;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;
  final int totalLoads;
  final int panelOpens;
  final String? lastWidgetVersion;
  final String? lastPosition;
  final String? lastPagePath;
  final bool isBlocked;
  final String? blockedReason;
  final DateTime? blockedAt;

  WidgetSiteModel({
    required this.id,
    required this.userId,
    this.userEmail,
    required this.siteKey,
    required this.hostname,
    required this.firstSeenAt,
    required this.lastSeenAt,
    required this.totalLoads,
    required this.panelOpens,
    this.lastWidgetVersion,
    this.lastPosition,
    this.lastPagePath,
    required this.isBlocked,
    this.blockedReason,
    this.blockedAt,
  });

  factory WidgetSiteModel.fromJson(Map<String, dynamic> json) {
    return WidgetSiteModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String?,
      siteKey: json['siteKey'] as String? ?? '',
      hostname: json['hostname'] as String? ?? '',
      firstSeenAt: DateTime.tryParse(json['firstSeenAt'] as String? ?? '') ?? DateTime.now(),
      lastSeenAt: DateTime.tryParse(json['lastSeenAt'] as String? ?? '') ?? DateTime.now(),
      totalLoads: (json['totalLoads'] as num?)?.toInt() ?? 0,
      panelOpens: (json['panelOpens'] as num?)?.toInt() ?? 0,
      lastWidgetVersion: json['lastWidgetVersion'] as String?,
      lastPosition: json['lastPosition'] as String?,
      lastPagePath: json['lastPagePath'] as String?,
      isBlocked: json['isBlocked'] as bool? ?? false,
      blockedReason: json['blockedReason'] as String?,
      blockedAt: json['blockedAt'] != null
          ? DateTime.tryParse(json['blockedAt'] as String)
          : null,
    );
  }
}

class UserWidgetSummaryModel {
  final String widgetKey;
  final int totalSites;
  final int activeSites;
  final int blockedSites;
  final int totalLoads;
  final int totalPanelOpens;
  final List<WidgetSiteModel> sites;
  final Map<String, int> topFeatures;

  UserWidgetSummaryModel({
    required this.widgetKey,
    required this.totalSites,
    required this.activeSites,
    required this.blockedSites,
    required this.totalLoads,
    required this.totalPanelOpens,
    required this.sites,
    required this.topFeatures,
  });

  factory UserWidgetSummaryModel.fromJson(Map<String, dynamic> json) {
    final featuresRaw = json['topFeatures'] as Map<String, dynamic>? ?? {};
    return UserWidgetSummaryModel(
      widgetKey: json['widgetKey'] as String? ?? '',
      totalSites: (json['totalSites'] as num?)?.toInt() ?? 0,
      activeSites: (json['activeSites'] as num?)?.toInt() ?? 0,
      blockedSites: (json['blockedSites'] as num?)?.toInt() ?? 0,
      totalLoads: (json['totalLoads'] as num?)?.toInt() ?? 0,
      totalPanelOpens: (json['totalPanelOpens'] as num?)?.toInt() ?? 0,
      sites: (json['sites'] as List<dynamic>? ?? [])
          .map((e) => WidgetSiteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topFeatures: featuresRaw.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}

class AdminOverviewModel {
  final int totalUsers;
  final int activeUsers;
  final int totalScans;
  final int completedScans;
  final int averageComplianceScore;
  final int totalWidgetSites;
  final int activeWidgetSites7d;
  final int blockedWidgetSites;
  final int totalWidgetLoads;
  final int totalPanelOpens;
  final Map<String, int> topFeatures;

  AdminOverviewModel({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalScans,
    required this.completedScans,
    required this.averageComplianceScore,
    required this.totalWidgetSites,
    required this.activeWidgetSites7d,
    required this.blockedWidgetSites,
    required this.totalWidgetLoads,
    required this.totalPanelOpens,
    required this.topFeatures,
  });

  factory AdminOverviewModel.fromJson(Map<String, dynamic> json) {
    final featuresRaw = json['topFeatures'] as Map<String, dynamic>? ?? {};
    return AdminOverviewModel(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      activeUsers: (json['activeUsers'] as num?)?.toInt() ?? 0,
      totalScans: (json['totalScans'] as num?)?.toInt() ?? 0,
      completedScans: (json['completedScans'] as num?)?.toInt() ?? 0,
      averageComplianceScore: (json['averageComplianceScore'] as num?)?.toInt() ?? 0,
      totalWidgetSites: (json['totalWidgetSites'] as num?)?.toInt() ?? 0,
      activeWidgetSites7d: (json['activeWidgetSites7d'] as num?)?.toInt() ?? 0,
      blockedWidgetSites: (json['blockedWidgetSites'] as num?)?.toInt() ?? 0,
      totalWidgetLoads: (json['totalWidgetLoads'] as num?)?.toInt() ?? 0,
      totalPanelOpens: (json['totalPanelOpens'] as num?)?.toInt() ?? 0,
      topFeatures: featuresRaw.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }
}

class AdminUserSummaryModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String widgetKey;
  final bool isActive;
  final int scanCount;
  final int averageScore;
  final int widgetSiteCount;
  final int activeWidgetSiteCount;
  final int totalWidgetLoads;
  final List<WidgetSiteModel> widgetSites;

  bool get isAdmin => role.toLowerCase() == 'admin';

  AdminUserSummaryModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.widgetKey,
    required this.isActive,
    required this.scanCount,
    required this.averageScore,
    required this.widgetSiteCount,
    required this.activeWidgetSiteCount,
    required this.totalWidgetLoads,
    required this.widgetSites,
  });

  factory AdminUserSummaryModel.fromJson(Map<String, dynamic> json) {
    return AdminUserSummaryModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      widgetKey: json['widgetKey'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      scanCount: (json['scanCount'] as num?)?.toInt() ?? 0,
      averageScore: (json['averageScore'] as num?)?.toInt() ?? 0,
      widgetSiteCount: (json['widgetSiteCount'] as num?)?.toInt() ?? 0,
      activeWidgetSiteCount: (json['activeWidgetSiteCount'] as num?)?.toInt() ?? 0,
      totalWidgetLoads: (json['totalWidgetLoads'] as num?)?.toInt() ?? 0,
      widgetSites: (json['widgetSites'] as List<dynamic>? ?? [])
          .map((e) => WidgetSiteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BlockedDomainModel {
  final String domain;
  final String? reason;
  final DateTime blockedAt;

  BlockedDomainModel({
    required this.domain,
    this.reason,
    required this.blockedAt,
  });

  factory BlockedDomainModel.fromJson(Map<String, dynamic> json) {
    return BlockedDomainModel(
      domain: json['domain'] as String? ?? '',
      reason: json['reason'] as String?,
      blockedAt: DateTime.tryParse(json['blockedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class AdminWidgetInventoryModel {
  final List<WidgetSiteModel> sites;
  final List<BlockedDomainModel> blockedDomains;

  AdminWidgetInventoryModel({
    required this.sites,
    required this.blockedDomains,
  });

  factory AdminWidgetInventoryModel.fromJson(Map<String, dynamic> json) {
    return AdminWidgetInventoryModel(
      sites: (json['sites'] as List<dynamic>? ?? [])
          .map((e) => WidgetSiteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      blockedDomains: (json['blockedDomains'] as List<dynamic>? ?? [])
          .map((e) => BlockedDomainModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
