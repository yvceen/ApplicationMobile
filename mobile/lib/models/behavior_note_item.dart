class BehaviorNoteItem {
  const BehaviorNoteItem({
    required this.id,
    required this.studentName,
    required this.classroomName,
    required this.type,
    required this.description,
    required this.dateLabel,
    required this.author,
  });

  final int id;
  final String studentName;
  final String classroomName;
  final String type;
  final String description;
  final String dateLabel;
  final String author;

  factory BehaviorNoteItem.fromJson(Map<String, dynamic> json) {
    return BehaviorNoteItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      studentName: (json['student_name'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      dateLabel: (json['date_label'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
    );
  }
}
