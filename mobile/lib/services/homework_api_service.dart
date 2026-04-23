import 'package:mobile/models/homework_item.dart';
import 'package:mobile/services/api_client.dart';

class HomeworkApiService {
  const HomeworkApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<HomeworkListResult> fetchHomeworks({required String token}) async {
    final json = await _apiClient.get('/mobile/homeworks', token: token);
    final items = json['items'] as List<dynamic>? ?? <dynamic>[];

    return HomeworkListResult(
      items: items
          .whereType<Map<String, dynamic>>()
          .map(HomeworkItem.fromJson)
          .toList(),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  Future<HomeworkItem> fetchHomework({
    required String token,
    required int homeworkId,
  }) async {
    final json = await _apiClient.get('/mobile/homeworks/$homeworkId', token: token);
    final itemJson = json['item'];
    return HomeworkItem.fromJson(
      itemJson is Map<String, dynamic> ? itemJson : const <String, dynamic>{},
    );
  }

  Future<void> markHomeworkRead({
    required String token,
    required int homeworkId,
  }) async {
    await _apiClient.post('/mobile/homeworks/$homeworkId/read', token: token);
  }
}
