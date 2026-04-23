class MessageComposeRecipient {
  const MessageComposeRecipient({
    required this.id,
    required this.name,
    required this.meta,
  });

  final int id;
  final String name;
  final String meta;

  factory MessageComposeRecipient.fromJson(Map<String, dynamic> json) {
    return MessageComposeRecipient(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      meta: (json['meta'] as String?) ?? '',
    );
  }
}

class MessageComposeData {
  const MessageComposeData({
    required this.role,
    required this.classrooms,
    required this.parents,
    required this.teachers,
    required this.recipients,
  });

  final String role;
  final List<MessageComposeRecipient> classrooms;
  final List<MessageComposeRecipient> parents;
  final List<MessageComposeRecipient> teachers;
  final List<MessageComposeRecipient> recipients;

  bool get canCompose =>
      classrooms.isNotEmpty ||
      parents.isNotEmpty ||
      teachers.isNotEmpty ||
      recipients.isNotEmpty;

  factory MessageComposeData.fromJson(Map<String, dynamic> json) {
    List<MessageComposeRecipient> parseList(Object? value) {
      final list = value as List<dynamic>? ?? const <dynamic>[];
      return list
          .whereType<Map<String, dynamic>>()
          .map(MessageComposeRecipient.fromJson)
          .toList();
    }

    return MessageComposeData(
      role: (json['role'] as String?) ?? '',
      classrooms: parseList(json['classrooms']),
      parents: parseList(json['parents']),
      teachers: parseList(json['teachers']),
      recipients: parseList(json['recipients']),
    );
  }
}
