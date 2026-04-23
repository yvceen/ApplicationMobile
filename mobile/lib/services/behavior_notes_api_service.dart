import 'package:mobile/models/behavior_note_item.dart';
import 'package:mobile/services/api_client.dart';

class BehaviorNotesApiService {
  const BehaviorNotesApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<BehaviorNoteItem>> fetchNotes({required String token}) async {
    final json = await _apiClient.get('/behavior-notes', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? const <dynamic>[];

    return itemsJson.whereType<Map<String, dynamic>>().map(BehaviorNoteItem.fromJson).toList();
  }
}
