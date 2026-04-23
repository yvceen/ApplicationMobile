import 'package:flutter/material.dart';
import 'package:mobile/core/navigation/app_notification_router.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/notifications/notification_unread_controller.dart';
import 'package:mobile/models/app_notification_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/notifications_api_service.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.token,
    this.embedded = false,
  });

  final String token;
  final bool embedded;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationsApiService _notificationsApiService =
      NotificationsApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<AppNotificationItem> _items = const <AppNotificationItem>[];
  _NotificationFilter _filter = _NotificationFilter.all;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final inbox = await _notificationsApiService.fetchInbox(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = inbox.items;
        _isLoading = false;
      });
      NotificationUnreadController.instance.setUnreadCount(inbox.unreadCount);
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _errorMessage = l10n.unableToLoadNotificationsNow;
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(AppNotificationItem item) async {
    if (item.isRead) {
      return;
    }

    await _notificationsApiService.markAsRead(
      token: widget.token,
      notificationId: item.id,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _items = _items
          .map(
            (AppNotificationItem candidate) => candidate.id == item.id
                ? AppNotificationItem(
                    id: candidate.id,
                    type: candidate.type,
                    title: candidate.title,
                    body: candidate.body,
                    data: candidate.data,
                    createdAt: candidate.createdAt,
                    readAt: DateTime.now(),
                  )
                : candidate,
          )
          .toList();
    });
    NotificationUnreadController.instance
        .setUnreadCount(_items.where((AppNotificationItem candidate) => !candidate.isRead).length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = _buildBody();
    if (widget.embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: const <Widget>[AppShellActions()],
      ),
      body: body,
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);

    if (_isLoading) {
      return AppStateView(
        icon: Icons.notifications_active_outlined,
        title: l10n.loadingNotifications,
        message: l10n.loadingNotificationsMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.notificationsUnavailable,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadNotifications,
      );
    }

    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.notifications_none_rounded,
        title: l10n.notificationsEmptyTitle,
        message: l10n.notificationsEmptyMessage,
      );
    }

    final unreadCount = _items.where((AppNotificationItem item) => !item.isRead).length;
    final filteredItems = _filteredItems();

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: filteredItems.isEmpty ? 3 : filteredItems.length + 2,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(
                        Icons.notifications_active_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.schoolInbox, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            l10n.unreadNotificationsSummary(unreadCount, _items.length),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (index == 1) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _FilterChip(
                  label: l10n.messagesFilterAll,
                  selected: _filter == _NotificationFilter.all,
                  onTap: () => setState(() => _filter = _NotificationFilter.all),
                ),
                _FilterChip(
                  label: l10n.messagesFilterUnread,
                  selected: _filter == _NotificationFilter.unread,
                  onTap: () => setState(() => _filter = _NotificationFilter.unread),
                ),
                _FilterChip(
                  label: l10n.messagesFilterMessages,
                  selected: _filter == _NotificationFilter.messages,
                  onTap: () => setState(() => _filter = _NotificationFilter.messages),
                ),
                _FilterChip(
                  label: l10n.messagesFilterSchool,
                  selected: _filter == _NotificationFilter.school,
                  onTap: () => setState(() => _filter = _NotificationFilter.school),
                ),
              ],
            );
          }

          if (filteredItems.isEmpty) {
            return AppStateView(
              icon: Icons.notifications_none_rounded,
              title: l10n.notificationsEmptyTitle,
              message: l10n.notificationsEmptyMessage,
            );
          }

          final item = filteredItems[index - 2];

          return Dismissible(
            key: ValueKey<int>(item.id),
            direction: item.isRead ? DismissDirection.none : DismissDirection.endToStart,
            background: const SizedBox.shrink(),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                l10n.markRead,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
            confirmDismiss: (_) async {
              await _markAsRead(item);
              return false;
            },
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  await _markAsRead(item);
                  if (!context.mounted) {
                    return;
                  }
                  await AppNotificationRouter.open(
                    context: context,
                    token: widget.token,
                    data: <String, dynamic>{
                      'type': item.type,
                      ...item.data,
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: item.isRead
                            ? Theme.of(context).colorScheme.surfaceContainerHighest
                            : _accentColorFor(item).withValues(alpha: 0.14),
                        child: Icon(
                          _iconFor(item),
                          color: _accentColorFor(item),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.backendText(item.title),
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      l10n.newLabel,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: Theme.of(context).colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.backendText(item.body),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (item.createdAt != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                _formatDate(item.createdAt!),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<AppNotificationItem> _filteredItems() {
    switch (_filter) {
      case _NotificationFilter.unread:
        return _items.where((AppNotificationItem item) => !item.isRead).toList();
      case _NotificationFilter.messages:
        return _items
            .where((AppNotificationItem item) => item.type.toLowerCase().contains('message'))
            .toList();
      case _NotificationFilter.school:
        return _items
            .where((AppNotificationItem item) => !item.type.toLowerCase().contains('message'))
            .toList();
      case _NotificationFilter.all:
        return _items;
    }
  }

  IconData _iconFor(AppNotificationItem item) {
    if (item.type.toLowerCase().contains('message')) {
      return item.isRead ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined;
    }
    return Icons.notifications_active_outlined;
  }

  Color _accentColorFor(AppNotificationItem item) {
    if (item.type.toLowerCase().contains('message')) {
      return Theme.of(context).colorScheme.primary;
    }
    return Theme.of(context).colorScheme.secondary;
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

enum _NotificationFilter { all, unread, messages, school }

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
