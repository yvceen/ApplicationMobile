import 'package:mobile/models/app_notification_item.dart';
import 'package:mobile/services/api_client.dart';

class NotificationsInbox {
  const NotificationsInbox({
    required this.items,
    required this.unreadCount,
  });

  final List<AppNotificationItem> items;
  final int unreadCount;
}

class NotificationsApiService {
  const NotificationsApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<NotificationsInbox> fetchInbox({required String token}) async {
    final json = await _apiClient.get('/notifications', token: token);
    final itemsJson = json['items'] as List<dynamic>? ?? <dynamic>[];
    final items = itemsJson
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationItem.fromJson)
        .toList();

    return NotificationsInbox(
      items: items,
      unreadCount: (json['unread_count'] as num?)?.toInt() ??
          items.where((AppNotificationItem item) => !item.isRead).length,
    );
  }

  Future<List<AppNotificationItem>> fetchNotifications({required String token}) async {
    return (await fetchInbox(token: token)).items;
  }

  Future<void> markAsRead({
    required String token,
    required int notificationId,
  }) async {
    await _apiClient.post('/notifications/$notificationId/read', token: token);
  }
}
