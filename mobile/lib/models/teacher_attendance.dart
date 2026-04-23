class TeacherAttendanceClassroom {
  const TeacherAttendanceClassroom({
    required this.id,
    required this.name,
    required this.levelName,
  });

  final int id;
  final String name;
  final String levelName;

  factory TeacherAttendanceClassroom.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceClassroom(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      levelName: (json['level_name'] as String?) ?? '',
    );
  }

  String get label => levelName.isEmpty ? name : '$name - $levelName';
}

class TeacherAttendanceStatusOption {
  const TeacherAttendanceStatusOption({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory TeacherAttendanceStatusOption.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceStatusOption(
      value: (json['value'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
    );
  }
}

class TeacherAttendanceMeta {
  const TeacherAttendanceMeta({
    required this.classrooms,
    required this.statuses,
    required this.defaultDate,
  });

  final List<TeacherAttendanceClassroom> classrooms;
  final List<TeacherAttendanceStatusOption> statuses;
  final DateTime defaultDate;

  factory TeacherAttendanceMeta.fromJson(Map<String, dynamic> json) {
    final String rawDate = (json['default_date'] as String?) ?? '';

    return TeacherAttendanceMeta(
      classrooms: ((json['classrooms'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TeacherAttendanceClassroom.fromJson)
          .toList(),
      statuses: ((json['statuses'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TeacherAttendanceStatusOption.fromJson)
          .toList(),
      defaultDate: DateTime.tryParse(rawDate) ?? DateTime.now(),
    );
  }
}

class TeacherAttendanceStudent {
  const TeacherAttendanceStudent({
    required this.id,
    required this.name,
    required this.status,
    required this.note,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String status;
  final String note;
  final DateTime? updatedAt;

  TeacherAttendanceStudent copyWith({
    String? status,
    String? note,
  }) {
    return TeacherAttendanceStudent(
      id: id,
      name: name,
      status: status ?? this.status,
      note: note ?? this.note,
      updatedAt: updatedAt,
    );
  }

  factory TeacherAttendanceStudent.fromJson(Map<String, dynamic> json) {
    final String updatedAt = (json['updated_at'] as String?) ?? '';

    return TeacherAttendanceStudent(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'present',
      note: (json['note'] as String?) ?? '',
      updatedAt: DateTime.tryParse(updatedAt),
    );
  }
}

class TeacherAttendanceSummary {
  const TeacherAttendanceSummary({
    required this.total,
    required this.present,
    required this.absent,
    required this.late,
  });

  final int total;
  final int present;
  final int absent;
  final int late;

  factory TeacherAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      present: (json['present'] as num?)?.toInt() ?? 0,
      absent: (json['absent'] as num?)?.toInt() ?? 0,
      late: (json['late'] as num?)?.toInt() ?? 0,
    );
  }
}

class TeacherAttendanceRegister {
  const TeacherAttendanceRegister({
    required this.classroom,
    required this.date,
    required this.students,
    required this.summary,
    required this.hasExistingRecords,
  });

  final TeacherAttendanceClassroom classroom;
  final DateTime date;
  final List<TeacherAttendanceStudent> students;
  final TeacherAttendanceSummary summary;
  final bool hasExistingRecords;

  factory TeacherAttendanceRegister.fromJson(Map<String, dynamic> json) {
    return TeacherAttendanceRegister(
      classroom: TeacherAttendanceClassroom.fromJson(
        (json['classroom'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
      date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
      students: ((json['students'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TeacherAttendanceStudent.fromJson)
          .toList(),
      summary: TeacherAttendanceSummary.fromJson(
        (json['summary'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      ),
      hasExistingRecords: (json['has_existing_records'] as bool?) ?? false,
    );
  }
}
