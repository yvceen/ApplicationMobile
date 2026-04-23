class TeacherHomeworkOption {
  const TeacherHomeworkOption({
    required this.id,
    required this.name,
    this.levelName = '',
  });

  final int id;
  final String name;
  final String levelName;

  factory TeacherHomeworkOption.fromJson(Map<String, dynamic> json) {
    return TeacherHomeworkOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      levelName: (json['level_name'] as String?) ?? '',
    );
  }

  String get label => levelName.isEmpty ? name : '$name - $levelName';
}

class TeacherHomeworkComposeMeta {
  const TeacherHomeworkComposeMeta({
    required this.classrooms,
    required this.subjects,
    required this.attachmentsSupported,
  });

  final List<TeacherHomeworkOption> classrooms;
  final List<TeacherHomeworkOption> subjects;
  final bool attachmentsSupported;

  factory TeacherHomeworkComposeMeta.fromJson(Map<String, dynamic> json) {
    return TeacherHomeworkComposeMeta(
      classrooms: ((json['classrooms'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TeacherHomeworkOption.fromJson)
          .toList(),
      subjects: ((json['subjects'] as List<dynamic>?) ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(TeacherHomeworkOption.fromJson)
          .toList(),
      attachmentsSupported: (json['attachments_supported'] as bool?) ?? false,
    );
  }
}
