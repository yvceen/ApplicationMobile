class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.excerpt,
    required this.body,
    required this.date,
    required this.scope,
    required this.classroom,
    required this.coverUrl,
    required this.isPinned,
  });

  final int id;
  final String title;
  final String summary;
  final String excerpt;
  final String body;
  final DateTime? date;
  final String scope;
  final String classroom;
  final String? coverUrl;
  final bool isPinned;

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      excerpt: (json['excerpt'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      date: _parseDate(json['date']),
      scope: (json['scope'] as String?) ?? 'school',
      classroom: (json['classroom'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      isPinned: json['is_pinned'] == true,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value)?.toLocal();
  }
}
