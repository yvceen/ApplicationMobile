import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/messages/message_unread_controller.dart';
import 'package:mobile/models/message_thread.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/messages_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class MessageThreadScreen extends StatefulWidget {
  const MessageThreadScreen({
    super.key,
    required this.token,
    required this.threadId,
  });

  final String token;
  final int threadId;

  @override
  State<MessageThreadScreen> createState() => _MessageThreadScreenState();
}

class _MessageThreadScreenState extends State<MessageThreadScreen> {
  final MessagesApiService _messagesApiService = MessagesApiService(apiClient: ApiClient());
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _replyFocusNode = FocusNode();

  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  MessageThreadDetail? _detail;

  @override
  void initState() {
    super.initState();
    _loadThread();
  }

  @override
  void dispose() {
    _replyController.dispose();
    _replyFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadThread() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _messagesApiService.fetchThread(
        token: widget.token,
        threadId: widget.threadId,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _detail = detail;
        _isLoading = false;
      });
      _scrollToBottom();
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
        _errorMessage = l10n.messageThreadUnavailable;
        _isLoading = false;
      });
    }
  }

  Future<void> _sendReply() async {
    final l10n = AppLocalizations.of(context);
    final text = _replyController.text.trim();
    if (text.isEmpty) {
      return;
    }

    final previousText = _replyController.text;
    _replyController.clear();
    _replyFocusNode.requestFocus();

    setState(() {
      _isSending = true;
    });
    _scrollToBottom();

    try {
      await _messagesApiService.reply(
        token: widget.token,
        threadId: widget.threadId,
        body: text,
      );
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.messageReplySent)),
      );
      await _loadThread();
      await MessageUnreadController.instance.refresh(token: widget.token);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      _replyController.text = previousText;
      _replyController.selection = TextSelection.fromPosition(
        TextPosition(offset: _replyController.text.length),
      );
      messenger.showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subject = _detail?.thread?.subject;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          subject == null || subject.isEmpty
              ? l10n.messages
              : l10n.backendText(subject),
        ),
      ),
      body: _buildBody(l10n),
      bottomNavigationBar: _buildComposer(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _detail == null) {
      return AppStateView(
        icon: Icons.forum_outlined,
        title: l10n.loadingMessages,
        message: l10n.loadingMessagesMessage,
      );
    }

    if (_errorMessage != null && _detail == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.messages,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadThread,
      );
    }

    final detail = _detail;
    if (detail == null || detail.messages.isEmpty) {
      return AppStateView(
        icon: Icons.chat_bubble_outline_rounded,
        title: l10n.messagesEmptyTitle,
        message: l10n.messagesEmptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadThread,
      child: ListView.separated(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: detail.messages.length + 1,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      detail.thread?.participantLabel.isNotEmpty == true
                          ? l10n.backendText(detail.thread!.participantLabel)
                          : l10n.messages,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      detail.thread?.subject.isNotEmpty == true
                          ? l10n.backendText(detail.thread!.subject)
                          : l10n.messagesInboxSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          final message = detail.messages[index - 1];
          return Align(
            alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _MessageBubble(message: message),
            ),
          );
        },
      ),
    );
  }

  Widget? _buildComposer(AppLocalizations l10n) {
    final detail = _detail;
    if (detail == null) {
      return null;
    }

    if (!detail.canReply) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Text(
            l10n.messageReplyUnavailable,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _replyController,
                  focusNode: _replyFocusNode,
                  enabled: !_isSending,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _isSending ? null : _sendReply(),
                  decoration: InputDecoration(
                    labelText: l10n.messageReplyLabel,
                    hintText: l10n.messageReplyHint,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: _isSending ? null : _sendReply,
              style: FilledButton.styleFrom(
                minimumSize: const Size(56, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final MessageEntry message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final background = message.isMine
        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.10)
        : Theme.of(context).colorScheme.surfaceContainerLowest;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Card(
        color: background,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.backendText(message.senderName),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    l10n.backendText(message.status),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.backendText(message.body),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if ((message.pendingNotice ?? '').isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.backendText(message.pendingNotice!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
              if (message.rejectionReason.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.backendText(message.rejectionReason),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.error,
                      ),
                ),
              ],
              if (message.createdAt != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _formatDate(message.createdAt!),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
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
