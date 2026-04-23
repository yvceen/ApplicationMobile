import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/models/app_notification_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/notifications_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class DashboardNotificationsPreview extends StatefulWidget {
  const DashboardNotificationsPreview({
    super.key,
    required this.token,
    required this.title,
    required this.emptyMessage,
    required this.onOpenNotifications,
  });

  final String token;
  final String title;
  final String emptyMessage;
  final VoidCallback onOpenNotifications;

  @override
  State<DashboardNotificationsPreview> createState() => _DashboardNotificationsPreviewState();
}

class _DashboardNotificationsPreviewState extends State<DashboardNotificationsPreview> {
  final NotificationsApiService _notificationsApiService =
      NotificationsApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<AppNotificationItem> _items = const <AppNotificationItem>[];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    if (widget.token.isEmpty) {
      final l10n = AppLocalizations.of(context);
      setState(() {
        _isLoading = false;
        _errorMessage = l10n.sessionUnavailable;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _notificationsApiService.fetchNotifications(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = items.take(3).toList();
        _isLoading = false;
      });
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenNotifications,
                  child: Text(l10n.open),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              const _LoadingNotificationsPreview()
            else if (_errorMessage != null)
              AppStateView(
                icon: Icons.notifications_off_outlined,
                title: l10n.notificationsUnavailable,
                message: _errorMessage!,
                actionLabel: l10n.retry,
                onAction: _loadItems,
              )
            else if (_items.isEmpty)
              AppStateView(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationsEmptyTitle,
                message: widget.emptyMessage,
                actionLabel: l10n.refresh,
                onAction: _loadItems,
              )
            else
              Column(
                children: _items
                    .map(
                      (AppNotificationItem item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NotificationPreviewTile(item: item),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationPreviewTile extends StatelessWidget {
  const _NotificationPreviewTile({required this.item});

  final AppNotificationItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: item.isRead
            ? AppColors.surfaceMuted
            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Icon(
              item.isRead ? Icons.notifications_none_rounded : Icons.notifications_active_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.backendText(item.title), style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  l10n.backendText(item.body),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingNotificationsPreview extends StatelessWidget {
  const _LoadingNotificationsPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        3,
        (_) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ),
    );
  }
}
