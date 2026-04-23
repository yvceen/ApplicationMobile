class HomeworkAttachmentItem {
  const HomeworkAttachmentItem({
    required this.id,
    required this.name,
    required this.mime,
    required this.size,
    required this.downloadPath,
  });

  final int id;
  final String name;
  final String mime;
  final int size;
  final String downloadPath;

  factory HomeworkAttachmentItem.fromJson(Map<String, dynamic> json) {
    return HomeworkAttachmentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      mime: (json['mime'] as String?) ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      downloadPath: (json['download_path'] as String?) ?? '',
    );
  }
}

class HomeworkListResult {
  const HomeworkListResult({
    required this.items,
    required this.unreadCount,
  });

  final List<HomeworkItem> items;
  final int unreadCount;
}

class HomeworkItem {
  const HomeworkItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.status,
    required this.statusLabel,
    required this.classroomName,
    required this.teacherName,
    required this.subjectName,
    required this.affectedChildren,
    required this.attachments,
    required this.createdAt,
    required this.isNew,
  });

  final int id;
  final String title;
  final String description;
  final DateTime? dueAt;
  final String status;
  final String statusLabel;
  final String classroomName;
  final String teacherName;
  final String? subjectName;
  final List<String> affectedChildren;
  final List<HomeworkAttachmentItem> attachments;
  final DateTime? createdAt;
  final bool isNew;

  bool get isPending => status.toLowerCase() == 'pending';

  factory HomeworkItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) {
      if (value is! String || value.isEmpty) {
        return null;
      }

      return DateTime.tryParse(value)?.toLocal();
    }

    final attachmentsJson = json['attachments'] as List<dynamic>? ?? const <dynamic>[];
    final childrenJson = json['affected_children'] as List<dynamic>? ?? const <dynamic>[];

    return HomeworkItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      dueAt: parseDate(json['due_at']),
      status: (json['status'] as String?) ?? '',
      statusLabel: (json['status_label'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      teacherName: (json['teacher_name'] as String?) ?? '',
      subjectName: json['subject_name'] as String?,
      affectedChildren: childrenJson.map((dynamic item) => '$item').where((String item) => item.isNotEmpty).toList(),
      attachments: attachmentsJson
          .whereType<Map<String, dynamic>>()
          .map(HomeworkAttachmentItem.fromJson)
          .toList(),
      createdAt: parseDate(json['created_at']),
      isNew: (json['is_new'] as bool?) ?? false,
    );
  }
}
