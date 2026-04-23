import 'package:mobile/models/agenda_item.dart';
import 'package:mobile/services/api_client.dart';

class AgendaApiService {
  const AgendaApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<AgendaItem>> fetchAgenda({required String token}) async {
    final json = await _apiClient.get('/agenda', token: token);
    final items = json['items'] as List<dynamic>? ?? <dynamic>[];

    return items
        .whereType<Map<String, dynamic>>()
        .map(AgendaItem.fromJson)
        .toList();
  }
}
