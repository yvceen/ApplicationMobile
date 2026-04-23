import 'package:flutter/foundation.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/homework_api_service.dart';

class HomeworkUnreadController extends ChangeNotifier {
  HomeworkUnreadController._();

  static final HomeworkUnreadController instance = HomeworkUnreadController._();

  final HomeworkApiService _apiService = HomeworkApiService(apiClient: ApiClient());

  int _unreadCount = 0;
  bool _isLoading = false;

  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  Future<void> refresh({required String token}) async {
    if (token.isEmpty) {
      clear();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _apiService.fetchHomeworks(token: token);
      _unreadCount = result.unreadCount;
    } catch (_) {
      // Preserve the existing count when refresh fails.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    if (_unreadCount == 0 && !_isLoading) {
      return;
    }
    _unreadCount = 0;
    _isLoading = false;
    notifyListeners();
  }
}
