class AgendaItem {
  const AgendaItem({
    required this.id,
    required this.source,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.type,
    required this.typeKey,
    required this.description,
    required this.classroom,
  });

  final String id;
  final String source;
  final String title;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String type;
  final String typeKey;
  final String? description;
  final String? classroom;

  factory AgendaItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) {
      if (value is! String || value.isEmpty) {
        return null;
      }

      return DateTime.tryParse(value)?.toLocal();
    }

    return AgendaItem(
      id: (json['id'] as String?) ?? '',
      source: (json['source'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      startsAt: parseDate(json['starts_at']),
      endsAt: parseDate(json['ends_at']),
      type: (json['type'] as String?) ?? '',
      typeKey: (json['type_key'] as String?) ?? '',
      description: json['description'] as String?,
      classroom: json['classroom'] as String?,
    );
  }
}
