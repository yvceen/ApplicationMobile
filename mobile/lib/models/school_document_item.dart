class SchoolDocumentItem {
  const SchoolDocumentItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.audienceScope,
    required this.classroomName,
    required this.publishedLabel,
    required this.fileUrl,
    required this.mimeType,
    required this.sizeBytes,
  });

  final int id;
  final String title;
  final String summary;
  final String category;
  final String audienceScope;
  final String classroomName;
  final String publishedLabel;
  final String fileUrl;
  final String mimeType;
  final int sizeBytes;

  factory SchoolDocumentItem.fromJson(Map<String, dynamic> json) {
    return SchoolDocumentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      audienceScope: (json['audience_scope'] as String?) ?? '',
      classroomName: (json['classroom_name'] as String?) ?? '',
      publishedLabel: (json['published_label'] as String?) ?? '',
      fileUrl: (json['file_url'] as String?) ?? '',
      mimeType: (json['mime_type'] as String?) ?? '',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
    );
  }
}
