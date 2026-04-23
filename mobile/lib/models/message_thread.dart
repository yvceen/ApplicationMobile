class MessageThread {
  const MessageThread({
    required this.threadId,
    required this.messageId,
    required this.subject,
    required this.snippet,
    required this.status,
    required this.participantLabel,
    required this.senderName,
    required this.latestMessageAt,
    required this.unreadCount,
    required this.isLatestMine,
    required this.canReply,
  });

  final int threadId;
  final int messageId;
  final String subject;
  final String snippet;
  final String status;
  final String participantLabel;
  final String senderName;
  final DateTime? latestMessageAt;
  final int unreadCount;
  final bool isLatestMine;
  final bool canReply;

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    return MessageThread(
      threadId: (json['thread_id'] as num?)?.toInt() ?? 0,
      messageId: (json['message_id'] as num?)?.toInt() ?? 0,
      subject: (json['subject'] as String?) ?? '',
      snippet: (json['snippet'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      participantLabel: (json['participant_label'] as String?) ?? '',
      senderName: (json['sender_name'] as String?) ?? '',
      latestMessageAt: _parseDate(json['latest_message_at']),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      isLatestMine: (json['is_latest_mine'] as bool?) ?? false,
      canReply: (json['can_reply'] as bool?) ?? false,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value)?.toLocal();
  }
}

class MessageInboxData {
  const MessageInboxData({
    required this.threads,
    required this.unreadCount,
  });

  final List<MessageThread> threads;
  final int unreadCount;

  factory MessageInboxData.fromJson(Map<String, dynamic> json) {
    final threadsJson = json['threads'] as List<dynamic>? ?? const <dynamic>[];

    return MessageInboxData(
      threads: threadsJson
          .whereType<Map<String, dynamic>>()
          .map(MessageThread.fromJson)
          .toList(),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class MessageEntry {
  const MessageEntry({
    required this.id,
    required this.threadId,
    required this.senderName,
    required this.body,
    required this.status,
    required this.subject,
    required this.createdAt,
    required this.isMine,
    required this.rejectionReason,
    required this.pendingNotice,
    required this.snippet,
  });

  final int id;
  final int threadId;
  final String senderName;
  final String body;
  final String status;
  final String subject;
  final DateTime? createdAt;
  final bool isMine;
  final String rejectionReason;
  final String? pendingNotice;
  final String snippet;

  factory MessageEntry.fromJson(Map<String, dynamic> json) {
    return MessageEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      threadId: (json['thread_id'] as num?)?.toInt() ?? 0,
      senderName: (json['sender_name'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      subject: (json['subject'] as String?) ?? '',
      createdAt: MessageThread._parseDate(json['created_at']),
      isMine: (json['is_mine'] as bool?) ?? false,
      rejectionReason: (json['rejection_reason'] as String?) ?? '',
      pendingNotice: json['pending_notice'] as String?,
      snippet: (json['snippet'] as String?) ?? '',
    );
  }
}

class MessageThreadDetail {
  const MessageThreadDetail({
    required this.thread,
    required this.canReply,
    required this.messages,
  });

  final MessageThread? thread;
  final bool canReply;
  final List<MessageEntry> messages;

  factory MessageThreadDetail.fromJson(Map<String, dynamic> json) {
    final messagesJson = json['messages'] as List<dynamic>? ?? const <dynamic>[];

    return MessageThreadDetail(
      thread: json['thread'] is Map<String, dynamic>
          ? MessageThread.fromJson(json['thread'] as Map<String, dynamic>)
          : null,
      canReply: (json['can_reply'] as bool?) ?? false,
      messages: messagesJson
          .whereType<Map<String, dynamic>>()
          .map(MessageEntry.fromJson)
          .toList(),
    );
  }
}
