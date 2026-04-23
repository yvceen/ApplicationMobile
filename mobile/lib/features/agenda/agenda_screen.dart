import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/features/agenda/widgets/agenda_item_card.dart';
import 'package:mobile/models/agenda_item.dart';
import 'package:mobile/services/agenda_api_service.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:mobile/widgets/dashboard/section_title.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.token,
    this.embedded = false,
  });

  final String title;
  final String emptyMessage;
  final String token;
  final bool embedded;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  final AgendaApiService _agendaApiService = AgendaApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<AgendaItem> _items = <AgendaItem>[];

  @override
  void initState() {
    super.initState();
    _loadAgenda();
  }

  Future<void> _loadAgenda({bool isRefresh = false}) async {
    if (!isRefresh) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final items = await _agendaApiService.fetchAgenda(token: widget.token);
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _errorMessage = l10n.latestAgendaUnavailable;
      });
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = _buildBody();
    if (widget.embedded) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: const <Widget>[AppShellActions()],
      ),
      body: body,
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);

    if (_isLoading && _items.isEmpty) {
      return AppStateView(
        icon: Icons.event_repeat_rounded,
        title: l10n.loadingAgenda,
        message: l10n.loadingAgendaMessage,
      );
    }

    if (_errorMessage != null && _items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadAgenda(isRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            AppStateView(
              icon: Icons.cloud_off_rounded,
              title: l10n.agendaUnavailable,
              message: _errorMessage!,
              actionLabel: l10n.retry,
              onAction: _loadAgenda,
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadAgenda(isRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            AppStateView(
              icon: Icons.event_available_rounded,
              title: l10n.agendaEmptyTitle,
              message: widget.emptyMessage,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadAgenda(isRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _items.length + 1,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    title: widget.title,
                    subtitle: l10n.agendaListSubtitle,
                    trailingText: l10n.itemsCount(_items.length),
                  ),
                ],
              ),
            );
          }

          return AgendaItemCard(item: _items[index - 1]);
        },
      ),
    );
  }
}
