import 'package:mobile/models/app_notification_item.dart';
import 'package:mobile/models/app_update_info.dart';

class DashboardData {
  const DashboardData({
    required this.profile,
    required this.stats,
    required this.children,
    required this.student,
    required this.recentNotifications,
    required this.sections,
    required this.appUpdate,
  });

  final DashboardProfile profile;
  final List<DashboardStat> stats;
  final List<DashboardChild> children;
  final DashboardChild? student;
  final List<AppNotificationItem> recentNotifications;
  final List<DashboardSection> sections;
  final AppUpdateInfo? appUpdate;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final profileJson = json['profile'];
    final statsJson = json['stats'] as List<dynamic>? ?? const <dynamic>[];
    final childrenJson = json['children'] as List<dynamic>? ?? const <dynamic>[];
    final studentJson = json['student'];
    final recentNotificationsJson =
        json['recent_notifications'] as List<dynamic>? ?? const <dynamic>[];
    final sectionsJson = json['sections'] as List<dynamic>? ?? const <dynamic>[];
    final appUpdateJson = json['app_update'];

    return DashboardData(
      profile: DashboardProfile.fromJson(
        profileJson is Map<String, dynamic> ? profileJson : const <String, dynamic>{},
      ),
      stats: statsJson
          .whereType<Map<String, dynamic>>()
          .map(DashboardStat.fromJson)
          .toList(),
      children: childrenJson
          .whereType<Map<String, dynamic>>()
          .map(DashboardChild.fromJson)
          .toList(),
      student: studentJson is Map<String, dynamic> ? DashboardChild.fromJson(studentJson) : null,
      recentNotifications: recentNotificationsJson
          .whereType<Map<String, dynamic>>()
          .map(AppNotificationItem.fromJson)
          .toList(),
      sections: sectionsJson
          .whereType<Map<String, dynamic>>()
          .map(DashboardSection.fromJson)
          .toList(),
      appUpdate: appUpdateJson is Map<String, dynamic>
          ? AppUpdateInfo.fromJson(appUpdateJson)
          : null,
    );
  }
}

class DashboardProfile {
  const DashboardProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.roleLabel,
    required this.schoolId,
    required this.schoolName,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String roleLabel;
  final int? schoolId;
  final String schoolName;

  factory DashboardProfile.fromJson(Map<String, dynamic> json) {
    return DashboardProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      roleLabel: (json['role_label'] as String?) ?? '',
      schoolId: (json['school_id'] as num?)?.toInt(),
      schoolName: (json['school_name'] as String?) ?? '',
    );
  }
}

class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.caption,
    required this.iconKey,
  });

  final String label;
  final String value;
  final String caption;
  final String iconKey;

  factory DashboardStat.fromJson(Map<String, dynamic> json) {
    return DashboardStat(
      label: (json['label'] as String?) ?? '',
      value: (json['value'] as String?) ?? '',
      caption: (json['caption'] as String?) ?? '',
      iconKey: (json['icon'] as String?) ?? '',
    );
  }
}

class DashboardChild {
  const DashboardChild({
    required this.id,
    required this.name,
    required this.classroom,
    required this.attendanceStatus,
    required this.attendanceDate,
    required this.averageGrade,
  });

  final int id;
  final String name;
  final String classroom;
  final String attendanceStatus;
  final String? attendanceDate;
  final int? averageGrade;

  factory DashboardChild.fromJson(Map<String, dynamic> json) {
    return DashboardChild(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      classroom: (json['classroom'] as String?) ?? '',
      attendanceStatus: (json['attendance_status'] as String?) ?? '',
      attendanceDate: json['attendance_date'] as String?,
      averageGrade: (json['average_grade'] as num?)?.toInt(),
    );
  }
}

class DashboardSection {
  const DashboardSection({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.items,
  });

  final String key;
  final String title;
  final String subtitle;
  final String emptyMessage;
  final List<DashboardSectionItem> items;

  factory DashboardSection.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? const <dynamic>[];

    return DashboardSection(
      key: (json['key'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      emptyMessage: (json['empty_message'] as String?) ?? '',
      items: itemsJson
          .whereType<Map<String, dynamic>>()
          .map(DashboardSectionItem.fromJson)
          .toList(),
    );
  }
}

class DashboardSectionItem {
  const DashboardSectionItem({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.metadata,
    required this.badge,
    required this.iconKey,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final String metadata;
  final String badge;
  final String iconKey;

  factory DashboardSectionItem.fromJson(Map<String, dynamic> json) {
    return DashboardSectionItem(
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      trailing: (json['trailing'] as String?) ?? '',
      metadata: (json['metadata'] as String?) ?? '',
      badge: (json['badge'] as String?) ?? '',
      iconKey: (json['icon'] as String?) ?? '',
    );
  }
}
