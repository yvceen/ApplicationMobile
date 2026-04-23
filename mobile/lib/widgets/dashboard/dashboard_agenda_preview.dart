import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/models/agenda_item.dart';
import 'package:mobile/services/agenda_api_service.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class DashboardAgendaPreview extends StatefulWidget {
  const DashboardAgendaPreview({
    super.key,
    required this.token,
    required this.title,
    required this.emptyMessage,
    required this.onOpenAgenda,
  });

  final String token;
  final String title;
  final String emptyMessage;
  final VoidCallback onOpenAgenda;

  @override
  State<DashboardAgendaPreview> createState() => _DashboardAgendaPreviewState();
}

class _DashboardAgendaPreviewState extends State<DashboardAgendaPreview> {
  final AgendaApiService _agendaApiService = AgendaApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<AgendaItem> _items = const <AgendaItem>[];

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
      final items = await _agendaApiService.fetchAgenda(token: widget.token);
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
        _errorMessage = l10n.latestAgendaUnavailable;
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
                  onPressed: widget.onOpenAgenda,
                  child: Text(l10n.openAgenda),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              const _LoadingPreview()
            else if (_errorMessage != null)
              AppStateView(
                icon: Icons.wifi_tethering_error_rounded,
                title: l10n.agendaUnavailable,
                message: _errorMessage!,
                actionLabel: l10n.retry,
                onAction: _loadItems,
              )
            else if (_items.isEmpty)
              AppStateView(
                icon: Icons.event_note_rounded,
                title: l10n.nothingScheduledYet,
                message: widget.emptyMessage,
                actionLabel: l10n.refresh,
                onAction: _loadItems,
              )
            else
              Column(
                children: _items
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _AgendaPreviewTile(item: item),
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

class _AgendaPreviewTile extends StatelessWidget {
  const _AgendaPreviewTile({required this.item});

  final AgendaItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.backendText(item.title),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _dateRange(l10n, item.startsAt, item.endsAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if ((item.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.backendText(item.description!),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _dateRange(AppLocalizations l10n, DateTime? start, DateTime? end) {
    String fmt(DateTime? value) {
      if (value == null) {
        return l10n.datePending;
      }

      final dd = value.day.toString().padLeft(2, '0');
      final mm = value.month.toString().padLeft(2, '0');
      final hh = value.hour.toString().padLeft(2, '0');
      final min = value.minute.toString().padLeft(2, '0');
      return '$dd/$mm ${l10n.atTimeSeparator} $hh:$min';
    }

    if (start == null && end == null) {
      return l10n.datePending;
    }

    if (end == null) {
      return fmt(start);
    }

    return '${fmt(start)} - ${fmt(end)}';
  }
}

class _LoadingPreview extends StatelessWidget {
  const _LoadingPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        3,
        (index) => Padding(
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
