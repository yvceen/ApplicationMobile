import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/school_document_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/documents_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final DocumentsApiService _apiService = DocumentsApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<SchoolDocumentItem> _items = const <SchoolDocumentItem>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _apiService.fetchDocuments(token: widget.token);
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
        _errorMessage = AppLocalizations.of(context).documentsLoadError;
        _isLoading = false;
      });
    }
  }

  Future<void> _openDocument(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.documentsTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return AppStateView(
        icon: Icons.folder_copy_outlined,
        title: l10n.documentsTitle,
        message: l10n.documentsLoadingMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.documentsTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }

    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.folder_off_outlined,
        title: l10n.documentsTitle,
        message: l10n.documentsEmptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final item = _items[index];
          return Card(
            child: ListTile(
              title: Text(item.title),
              subtitle: Text(
                '${item.summary.isNotEmpty ? item.summary : item.category} • ${item.publishedLabel}',
              ),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: item.fileUrl.isEmpty ? null : () => _openDocument(item.fileUrl),
            ),
          );
        },
      ),
    );
  }
}
