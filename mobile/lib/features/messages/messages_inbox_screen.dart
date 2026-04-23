import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/messages/message_compose_screen.dart';
import 'package:mobile/features/messages/message_thread_screen.dart';
import 'package:mobile/features/messages/message_unread_controller.dart';
import 'package:mobile/models/message_thread.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/messages_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class MessagesInboxScreen extends StatefulWidget {
  const MessagesInboxScreen({
    super.key,
    required this.token,
    required this.userRole,
  });

  final String token;
  final String userRole;

  @override
  State<MessagesInboxScreen> createState() => _MessagesInboxScreenState();
}

class _MessagesInboxScreenState extends State<MessagesInboxScreen> {
  final MessagesApiService _messagesApiService = MessagesApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<MessageThread> _threads = const <MessageThread>[];

  @override
  void initState() {
    super.initState();
    _loadThreads();
  }

  Future<void> _loadThreads() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final inbox = await _messagesApiService.fetchInbox(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _threads = inbox.threads;
        _isLoading = false;
      });
      MessageUnreadController.instance.refresh(token: widget.token);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _errorMessage = l10n.unableToLoadWorkspace;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messages),
        actions: <Widget>[
          if (widget.userRole.trim().toLowerCase() != 'director')
            IconButton(
              tooltip: l10n.messageComposeTitle,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MessageComposeScreen(
                      token: widget.token,
                      userRole: widget.userRole,
                    ),
                  ),
                );
                if (!context.mounted) {
                  return;
                }
                await _loadThreads();
              },
            ),
        ],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _threads.isEmpty) {
      return AppStateView(
        icon: Icons.mark_email_unread_outlined,
        title: l10n.loadingMessages,
        message: l10n.loadingMessagesMessage,
      );
    }

    if (_errorMessage != null && _threads.isEmpty) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.messages,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadThreads,
      );
    }

    if (_threads.isEmpty) {
      return AppStateView(
        icon: Icons.chat_bubble_outline_rounded,
        title: l10n.messagesEmptyTitle,
        message: l10n.messagesEmptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadThreads,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _threads.length + 1,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.forum_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.messages,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.messagesInboxSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          final thread = _threads[index - 1];
          return _MessageThreadCard(
            thread: thread,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MessageThreadScreen(
                    token: widget.token,
                    threadId: thread.threadId,
                  ),
                ),
              );
              if (!context.mounted) {
                return;
              }
              await _loadThreads();
            },
          );
        },
      ),
    );
  }
}

class _MessageThreadCard extends StatelessWidget {
  const _MessageThreadCard({
    required this.thread,
    required this.onTap,
  });

  final MessageThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CircleAvatar(
                backgroundColor: thread.unreadCount > 0
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.14)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Icon(
                  thread.unreadCount > 0 ? Icons.mark_email_unread_outlined : Icons.mark_email_read_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            thread.participantLabel.isNotEmpty
                                ? l10n.backendText(thread.participantLabel)
                                : l10n.backendText(thread.senderName),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (thread.unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${thread.unreadCount}',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.backendText(thread.subject),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.backendText(thread.snippet),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        if (thread.latestMessageAt != null)
                          Expanded(
                            child: Text(
                              _formatDate(thread.latestMessageAt!),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        if (thread.canReply)
                          Text(
                            l10n.messageReplyLabel,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime value) {
    final dd = value.day.toString().padLeft(2, '0');
    final mm = value.month.toString().padLeft(2, '0');
    final yyyy = value.year.toString();
    final hh = value.hour.toString().padLeft(2, '0');
    final min = value.minute.toString().padLeft(2, '0');

    return '$dd/$mm/$yyyy $hh:$min';
  }
}
