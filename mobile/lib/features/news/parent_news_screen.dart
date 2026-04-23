import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/news/news_detail_screen.dart';
import 'package:mobile/models/news_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/news_api_service.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class ParentNewsScreen extends StatefulWidget {
  const ParentNewsScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<ParentNewsScreen> createState() => _ParentNewsScreenState();
}

class _ParentNewsScreenState extends State<ParentNewsScreen> {
  final NewsApiService _newsApiService = NewsApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<NewsItem> _items = const <NewsItem>[];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _newsApiService.fetchNews(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = items;
        _isLoading = false;
      });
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
      setState(() {
        _errorMessage = AppLocalizations.of(context).newsLoadError;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.newsTitle),
        actions: const <Widget>[AppShellActions()],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return AppStateView(
        icon: Icons.campaign_outlined,
        title: l10n.newsTitle,
        message: l10n.newsLoadingMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.newsTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadNews,
      );
    }

    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.newspaper_outlined,
        title: l10n.newsEmptyTitle,
        message: l10n.newsEmptyMessage,
      );
    }

    final dateFormat = DateFormat('dd/MM/yyyy');

    return RefreshIndicator(
      onRefresh: _loadNews,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final item = _items[index];
          final subtitle = item.summary.isNotEmpty ? item.summary : item.excerpt;

          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NewsDetailScreen(
                      token: widget.token,
                      newsId: item.id,
                      initialItem: item,
                    ),
                  ),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if ((item.coverUrl ?? '').isNotEmpty)
                    Image.network(
                      item.coverUrl!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (item.isPinned)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  l10n.newsPinnedLabel,
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _MetaChip(label: item.date != null ? dateFormat.format(item.date!) : '-'),
                            _MetaChip(label: item.classroom.isNotEmpty ? item.classroom : l10n.newsSchoolAudience),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
