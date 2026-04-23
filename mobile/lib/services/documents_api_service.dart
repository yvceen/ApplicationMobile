import 'package:mobile/models/school_document_item.dart';
import 'package:mobile/services/api_client.dart';

class DocumentsApiService {
  const DocumentsApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<SchoolDocumentItem>> fetchDocuments({required String token}) async {
    final json = await _apiClient.get('/documents', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? const <dynamic>[];

    return itemsJson.whereType<Map<String, dynamic>>().map(SchoolDocumentItem.fromJson).toList();
  }
}
