import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/news_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/news_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({
    super.key,
    required this.token,
    required this.newsId,
    this.initialItem,
  });

  final String token;
  final int newsId;
  final NewsItem? initialItem;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final NewsApiService _newsApiService = NewsApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  NewsItem? _item;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    _isLoading = widget.initialItem == null;
    _loadNews();
  }

  Future<void> _loadNews() async {
    try {
      final item = await _newsApiService.fetchNewsItem(
        token: widget.token,
        newsId: widget.newsId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _item = item;
        _isLoading = false;
        _errorMessage = null;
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
      appBar: AppBar(title: Text(l10n.newsTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _item == null) {
      return AppStateView(
        icon: Icons.campaign_outlined,
        title: l10n.newsTitle,
        message: l10n.newsLoadingMessage,
      );
    }

    if (_errorMessage != null && _item == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.newsTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadNews,
      );
    }

    final item = _item;
    if (item == null) {
      return AppStateView(
        icon: Icons.newspaper_outlined,
        title: l10n.newsTitle,
        message: l10n.newsLoadError,
      );
    }

    final dateFormat = DateFormat('dd/MM/yyyy');

    return RefreshIndicator(
      onRefresh: _loadNews,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if ((item.coverUrl ?? '').isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                item.coverUrl!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          Card(
            margin: const EdgeInsets.only(top: 16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _DetailChip(label: item.date != null ? dateFormat.format(item.date!) : '-'),
                      _DetailChip(label: item.classroom.isNotEmpty ? item.classroom : l10n.newsSchoolAudience),
                      if (item.isPinned) _DetailChip(label: l10n.newsPinnedLabel),
                    ],
                  ),
                  if (item.summary.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 18),
                    Text(item.summary, style: Theme.of(context).textTheme.titleMedium),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    item.body.isNotEmpty ? item.body : item.excerpt,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.label});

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
