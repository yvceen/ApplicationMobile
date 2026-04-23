import 'package:flutter/foundation.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/messages_api_service.dart';

class MessageUnreadController extends ChangeNotifier {
  MessageUnreadController._();

  static final MessageUnreadController instance = MessageUnreadController._();

  final MessagesApiService _messagesApiService = MessagesApiService(apiClient: ApiClient());

  int _unreadCount = 0;
  bool _isRefreshing = false;

  int get unreadCount => _unreadCount;

  Future<void> refresh({required String token}) async {
    if (_isRefreshing || token.isEmpty) {
      return;
    }

    _isRefreshing = true;
    try {
      final count = await _messagesApiService.fetchUnreadCount(token: token);
      if (_unreadCount != count) {
        _unreadCount = count;
        notifyListeners();
      }
    } catch (_) {
      // Badge refresh should never disrupt the rest of the app.
    } finally {
      _isRefreshing = false;
    }
  }

  void clear() {
    if (_unreadCount == 0) {
      return;
    }

    _unreadCount = 0;
    notifyListeners();
  }
}
