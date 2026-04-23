import 'package:mobile/models/transport_item.dart';
import 'package:mobile/services/api_client.dart';

class TransportApiService {
  const TransportApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<TransportItem>> fetchTransport({required String token}) async {
    final json = await _apiClient.get('/transport', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? const <dynamic>[];

    return itemsJson.whereType<Map<String, dynamic>>().map(TransportItem.fromJson).toList();
  }
}
