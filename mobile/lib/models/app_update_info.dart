class AppUpdateInfo {
  const AppUpdateInfo({
    required this.latestVersion,
    required this.minimumSupportedVersion,
    required this.updateMessage,
    required this.updateUrl,
    required this.platform,
  });

  final String latestVersion;
  final String minimumSupportedVersion;
  final String updateMessage;
  final String updateUrl;
  final String platform;

  bool get hasData => latestVersion.trim().isNotEmpty || minimumSupportedVersion.trim().isNotEmpty;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      latestVersion: (json['latest_version'] as String?) ?? '',
      minimumSupportedVersion: (json['minimum_supported_version'] as String?) ?? '',
      updateMessage: (json['update_message'] as String?) ?? '',
      updateUrl: (json['update_url'] as String?) ?? '',
      platform: (json['platform'] as String?) ?? 'all',
    );
  }
}
