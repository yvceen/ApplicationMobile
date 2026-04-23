import 'package:mobile/models/news_item.dart';
import 'package:mobile/services/api_client.dart';

class NewsApiService {
  const NewsApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<NewsItem>> fetchNews({required String token}) async {
    final json = await _apiClient.get('/news', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? <dynamic>[];

    return itemsJson
        .whereType<Map<String, dynamic>>()
        .map(NewsItem.fromJson)
        .toList();
  }

  Future<NewsItem> fetchNewsItem({
    required String token,
    required int newsId,
  }) async {
    final json = await _apiClient.get('/news/$newsId', token: token);
    final itemJson = json['item'];
    if (itemJson is! Map<String, dynamic>) {
      throw ApiException('Invalid news response.');
    }

    return NewsItem.fromJson(itemJson);
  }
}
