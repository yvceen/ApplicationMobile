class AppointmentChildOption {
  const AppointmentChildOption({
    required this.id,
    required this.name,
    required this.classroom,
  });

  final int id;
  final String name;
  final String classroom;

  factory AppointmentChildOption.fromJson(Map<String, dynamic> json) {
    return AppointmentChildOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      classroom: (json['classroom'] as String?) ?? '',
    );
  }
}

class AppointmentStudentSummary {
  const AppointmentStudentSummary({
    required this.id,
    required this.name,
    required this.classroom,
  });

  final int id;
  final String name;
  final String classroom;

  factory AppointmentStudentSummary.fromJson(Map<String, dynamic> json) {
    return AppointmentStudentSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      classroom: (json['classroom'] as String?) ?? '',
    );
  }
}

class AppointmentItem {
  const AppointmentItem({
    required this.id,
    required this.title,
    required this.message,
    required this.status,
    required this.scheduledAt,
    required this.adminNotes,
    required this.student,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String message;
  final String status;
  final DateTime? scheduledAt;
  final String adminNotes;
  final AppointmentStudentSummary? student;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppointmentItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) {
      if (value is! String || value.isEmpty) {
        return null;
      }

      return DateTime.tryParse(value)?.toLocal();
    }

    final studentJson = json['student'];

    return AppointmentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      message: (json['message'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      scheduledAt: parseDate(json['scheduled_at']),
      adminNotes: (json['admin_notes'] as String?) ?? '',
      student: studentJson is Map<String, dynamic>
          ? AppointmentStudentSummary.fromJson(studentJson)
          : null,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
}

class AppointmentsInbox {
  const AppointmentsInbox({
    required this.items,
    required this.children,
  });

  final List<AppointmentItem> items;
  final List<AppointmentChildOption> children;
}
