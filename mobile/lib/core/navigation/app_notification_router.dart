import 'package:flutter/material.dart';
import 'package:mobile/features/agenda/agenda_screen.dart';
import 'package:mobile/features/common/feature_placeholder_screen.dart';
import 'package:mobile/features/homework/homework_detail_screen.dart';
import 'package:mobile/features/messages/message_thread_screen.dart';
import 'package:mobile/features/news/news_detail_screen.dart';
import 'package:mobile/features/notifications/notifications_screen.dart';

class AppNotificationRouter {
  const AppNotificationRouter._();

  static String? targetKey(Map<String, dynamic> data) {
    final int? threadId = _intFrom(data['thread_id'] ?? data['threadId']);
    if (threadId != null && threadId > 0) {
      return 'message:$threadId';
    }

    final int? homeworkId = _intFrom(data['homework_id'] ?? data['homeworkId']);
    if (homeworkId != null && homeworkId > 0) {
      return 'homework:$homeworkId';
    }

    final int? pickupRequestId = _intFrom(
      data['pickup_request_id'] ?? data['pickupRequestId'],
    );
    if (pickupRequestId != null && pickupRequestId > 0) {
      return 'pickup_request:$pickupRequestId';
    }

    final int? eventId = _intFrom(data['event_id'] ?? data['eventId']);
    if (eventId != null && eventId > 0) {
      return 'event:$eventId';
    }

    final int? newsId = _intFrom(data['news_id'] ?? data['newsId']);
    if (newsId != null && newsId > 0) {
      return 'news:$newsId';
    }

    return null;
  }

  static bool canRoute(Map<String, dynamic> data) {
    return targetKey(data) != null;
  }

  static Route<void>? buildRoute({
    required String token,
    required Map<String, dynamic> data,
  }) {
    final int? threadId = _intFrom(data['thread_id'] ?? data['threadId']);
    if (threadId != null && threadId > 0) {
      return MaterialPageRoute<void>(
        builder: (_) => MessageThreadScreen(
          token: token,
          threadId: threadId,
        ),
      );
    }

    final int? homeworkId = _intFrom(data['homework_id'] ?? data['homeworkId']);
    if (homeworkId != null && homeworkId > 0) {
      return MaterialPageRoute<void>(
        builder: (_) => HomeworkDetailScreen(
          token: token,
          homeworkId: homeworkId,
        ),
      );
    }

    final int? pickupRequestId = _intFrom(
      data['pickup_request_id'] ?? data['pickupRequestId'],
    );
    if (pickupRequestId != null && pickupRequestId > 0) {
      return MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(token: token),
      );
    }

    final int? eventId = _intFrom(data['event_id'] ?? data['eventId']);
    if (eventId != null && eventId > 0) {
      final String agendaTitle = _stringFrom(
            data['title'] ??
                data['event_title'] ??
                data['eventTitle'] ??
                data['notification_title'],
          ) ??
          'Agenda';

      return MaterialPageRoute<void>(
        builder: (_) => AgendaScreen(
          title: agendaTitle,
          emptyMessage: 'No agenda items yet',
          token: token,
        ),
      );
    }

    final int? newsId = _intFrom(data['news_id'] ?? data['newsId']);
    if (newsId != null && newsId > 0) {
      return MaterialPageRoute<void>(
        builder: (_) => NewsDetailScreen(
          token: token,
          newsId: newsId,
        ),
      );
    }

    return MaterialPageRoute<void>(
      builder: (_) => const FeaturePlaceholderScreen(
        title: 'Notification',
        message: 'This notification is no longer available on mobile.',
      ),
    );
  }

  static Future<bool> open({
    required BuildContext context,
    required String token,
    required Map<String, dynamic> data,
  }) async {
    final route = buildRoute(token: token, data: data);
    if (route == null) {
      return false;
    }

    await Navigator.of(context).push(route);
    return true;
  }

  static int? _intFrom(Object? value) {
    if (value is num) {
      return value.toInt();
    }

    if (value is String && value.trim().isNotEmpty) {
      return int.tryParse(value.trim());
    }

    return null;
  }

  static String? _stringFrom(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }
}
