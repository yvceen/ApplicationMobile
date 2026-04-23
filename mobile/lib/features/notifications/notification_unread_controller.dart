import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/notifications_api_service.dart';

class NotificationUnreadController extends ChangeNotifier {
  NotificationUnreadController._();

  static final NotificationUnreadController instance = NotificationUnreadController._();

  final NotificationsApiService _notificationsApiService =
      NotificationsApiService(apiClient: ApiClient());

  String? _token;
  int _unreadCount = 0;
  bool _isRefreshing = false;

  int get unreadCount => _unreadCount;

  void bindToken(String? token) {
    final normalized = token?.trim();
    if (normalized == null || normalized.isEmpty) {
      clear();
      return;
    }

    if (_token == normalized) {
      return;
    }

    _token = normalized;
    unawaited(refresh());
  }

  Future<void> refresh({String? token}) async {
    final activeToken = (token ?? _token)?.trim();
    if (activeToken == null || activeToken.isEmpty) {
      clear();
      return;
    }

    _token = activeToken;
    if (_isRefreshing) {
      return;
    }

    _isRefreshing = true;
    try {
      final inbox = await _notificationsApiService.fetchInbox(token: activeToken);
      setUnreadCount(inbox.unreadCount);
    } catch (_) {
      // Preserve the last known unread count on transient API failures.
    } finally {
      _isRefreshing = false;
    }
  }

  void handleIncomingNotification() {
    setUnreadCount(_unreadCount + 1);
    unawaited(refresh());
  }

  void setUnreadCount(int count) {
    final normalized = count < 0 ? 0 : count;
    if (_unreadCount == normalized) {
      return;
    }

    _unreadCount = normalized;
    notifyListeners();
  }

  void clear() {
    _token = null;
    if (_unreadCount == 0) {
      return;
    }

    _unreadCount = 0;
    notifyListeners();
  }
}
