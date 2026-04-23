class SchoolLifeOverview {
  const SchoolLifeOverview({
    required this.summary,
    required this.recentScans,
    required this.pickupRequests,
    required this.behaviors,
    required this.studentsFollowUp,
  });

  final SchoolLifeSummary summary;
  final List<SchoolLifeScanRecord> recentScans;
  final List<SchoolLifePickupRequest> pickupRequests;
  final List<SchoolLifeBehaviorItem> behaviors;
  final List<SchoolLifeStudentFollowUp> studentsFollowUp;

  factory SchoolLifeOverview.fromJson(Map<String, dynamic> json) {
    final summaryJson = json['summary'];

    return SchoolLifeOverview(
      summary: SchoolLifeSummary.fromJson(
        summaryJson is Map<String, dynamic> ? summaryJson : const <String, dynamic>{},
      ),
      recentScans: (json['recent_scans'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SchoolLifeScanRecord.fromJson)
          .toList(),
      pickupRequests: (json['pickup_requests'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SchoolLifePickupRequest.fromJson)
          .toList(),
      behaviors: (json['behaviors'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SchoolLifeBehaviorItem.fromJson)
          .toList(),
      studentsFollowUp: (json['students_follow_up'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(SchoolLifeStudentFollowUp.fromJson)
          .toList(),
    );
  }
}

class SchoolLifeSummary {
  const SchoolLifeSummary({
    required this.presentToday,
    required this.absentToday,
    required this.lateToday,
    required this.pendingPickups,
  });

  final int presentToday;
  final int absentToday;
  final int lateToday;
  final int pendingPickups;

  factory SchoolLifeSummary.fromJson(Map<String, dynamic> json) {
    return SchoolLifeSummary(
      presentToday: (json['present_today'] as num?)?.toInt() ?? 0,
      absentToday: (json['absent_today'] as num?)?.toInt() ?? 0,
      lateToday: (json['late_today'] as num?)?.toInt() ?? 0,
      pendingPickups: (json['pending_pickups'] as num?)?.toInt() ?? 0,
    );
  }
}

class SchoolLifeScanRecord {
  const SchoolLifeScanRecord({
    required this.id,
    required this.studentName,
    required this.classroomName,
    required this.status,
    required this.statusLabel,
    required this.checkInAt,
    required this.checkOutAt,
    required this.date,
    required this.scannedBy,
  });

  final int id;
  final String studentName;
  final String classroomName;
  final String status;
  final String statusLabel;
  final String checkInAt;
  final String checkOutAt;
  final String date;
  final String scannedBy;

  factory SchoolLifeScanRecord.fromJson(Map<String, dynamic> json) {
    return SchoolLifeScanRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: (json['student_name'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      statusLabel: (json['status_label'] as String?) ?? '',
      checkInAt: (json['check_in_at'] as String?) ?? '',
      checkOutAt: (json['check_out_at'] as String?) ?? '',
      date: (json['date'] as String?) ?? '',
      scannedBy: (json['scanned_by'] as String?) ?? '',
    );
  }
}

class SchoolLifePickupRequest {
  const SchoolLifePickupRequest({
    required this.id,
    required this.studentName,
    required this.classroomName,
    required this.parentName,
    required this.parentPhone,
    required this.requestedPickupAt,
    required this.requestedPickupLabel,
    required this.status,
    required this.statusLabel,
    required this.decisionNote,
    required this.reviewedBy,
  });

  final int id;
  final String studentName;
  final String classroomName;
  final String parentName;
  final String parentPhone;
  final String? requestedPickupAt;
  final String requestedPickupLabel;
  final String status;
  final String statusLabel;
  final String decisionNote;
  final String reviewedBy;

  factory SchoolLifePickupRequest.fromJson(Map<String, dynamic> json) {
    return SchoolLifePickupRequest(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: (json['student_name'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      parentName: (json['parent_name'] as String?) ?? '',
      parentPhone: (json['parent_phone'] as String?) ?? '',
      requestedPickupAt: json['requested_pickup_at'] as String?,
      requestedPickupLabel: (json['requested_pickup_label'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      statusLabel: (json['status_label'] as String?) ?? '',
      decisionNote: (json['decision_note'] as String?) ?? '',
      reviewedBy: (json['reviewed_by'] as String?) ?? '',
    );
  }
}

class SchoolLifeBehaviorItem {
  const SchoolLifeBehaviorItem({
    required this.id,
    required this.studentName,
    required this.classroomName,
    required this.type,
    required this.typeLabel,
    required this.description,
    required this.date,
    required this.author,
  });

  final int id;
  final String studentName;
  final String classroomName;
  final String type;
  final String typeLabel;
  final String description;
  final String date;
  final String author;

  factory SchoolLifeBehaviorItem.fromJson(Map<String, dynamic> json) {
    return SchoolLifeBehaviorItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: (json['student_name'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      typeLabel: (json['type_label'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      date: (json['date'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
    );
  }
}

class SchoolLifeStudentFollowUp {
  const SchoolLifeStudentFollowUp({
    required this.id,
    required this.name,
    required this.classroomName,
    required this.parentName,
    required this.parentPhone,
    required this.absencesCount,
    required this.lateCount,
    required this.behaviorsCount,
    required this.gradesCount,
  });

  final int id;
  final String name;
  final String classroomName;
  final String parentName;
  final String parentPhone;
  final int absencesCount;
  final int lateCount;
  final int behaviorsCount;
  final int gradesCount;

  factory SchoolLifeStudentFollowUp.fromJson(Map<String, dynamic> json) {
    return SchoolLifeStudentFollowUp(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      parentName: (json['parent_name'] as String?) ?? '',
      parentPhone: (json['parent_phone'] as String?) ?? '',
      absencesCount: (json['absences_count'] as num?)?.toInt() ?? 0,
      lateCount: (json['late_count'] as num?)?.toInt() ?? 0,
      behaviorsCount: (json['behaviors_count'] as num?)?.toInt() ?? 0,
      gradesCount: (json['grades_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class AttendanceScanResult {
  const AttendanceScanResult({
    required this.message,
    required this.action,
    required this.record,
  });

  final String message;
  final String action;
  final SchoolLifeScanRecord? record;

  factory AttendanceScanResult.fromJson(Map<String, dynamic> json) {
    final recordJson = json['record'];
    return AttendanceScanResult(
      message: (json['message'] as String?) ?? '',
      action: (json['action'] as String?) ?? '',
      record: recordJson is Map<String, dynamic> ? SchoolLifeScanRecord.fromJson(recordJson) : null,
    );
  }
}
