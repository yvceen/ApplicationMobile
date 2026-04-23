import 'package:mobile/models/message_compose.dart';
import 'package:mobile/models/message_thread.dart';
import 'package:mobile/services/api_client.dart';

class MessagesApiService {
  const MessagesApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<MessageInboxData> fetchInbox({required String token}) async {
    final json = await _apiClient.get('/mobile/messages', token: token);
    return MessageInboxData.fromJson(json);
  }

  Future<List<MessageThread>> fetchThreads({required String token}) async {
    final inbox = await fetchInbox(token: token);
    return inbox.threads;
  }

  Future<int> fetchUnreadCount({required String token}) async {
    final inbox = await fetchInbox(token: token);
    return inbox.unreadCount;
  }

  Future<MessageThreadDetail> fetchThread({
    required String token,
    required int threadId,
  }) async {
    final json = await _apiClient.get('/mobile/messages/$threadId', token: token);
    return MessageThreadDetail.fromJson(json);
  }

  Future<MessageComposeData> fetchComposeData({required String token}) async {
    final json = await _apiClient.get('/mobile/messages/compose', token: token);
    return MessageComposeData.fromJson(json);
  }

  Future<int> createConversation({
    required String token,
    required String body,
    String? subject,
    int? classroomId,
    List<int> parentIds = const <int>[],
    List<int> teacherIds = const <int>[],
    int? recipientId,
  }) async {
    final Map<String, dynamic> bodyJson = <String, dynamic>{
      'body': body,
    };

    if (subject != null && subject.trim().isNotEmpty) {
      bodyJson['subject'] = subject.trim();
    }
    if (classroomId != null && classroomId > 0) {
      bodyJson['classroom_id'] = classroomId;
    }
    if (parentIds.isNotEmpty) {
      bodyJson['parent_ids'] = parentIds;
    }
    if (teacherIds.isNotEmpty) {
      bodyJson['teacher_ids'] = teacherIds;
    }
    if (recipientId != null && recipientId > 0) {
      bodyJson['recipient_id'] = recipientId;
    }

    final json = await _apiClient.post(
      '/mobile/messages',
      token: token,
      body: bodyJson,
    );

    return (json['thread_id'] as num?)?.toInt() ?? 0;
  }

  Future<MessageEntry> reply({
    required String token,
    required int threadId,
    required String body,
  }) async {
    final json = await _apiClient.post(
      '/mobile/messages/$threadId/reply',
      token: token,
      body: <String, dynamic>{'body': body},
    );
    final messageJson = json['message'];
    return MessageEntry.fromJson(
      messageJson is Map<String, dynamic> ? messageJson : const <String, dynamic>{},
    );
  }

  Future<void> markRead({
    required String token,
    required int threadId,
  }) async {
    await _apiClient.post('/mobile/messages/$threadId/read', token: token);
  }
}
