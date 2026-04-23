import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/behavior_note_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/behavior_notes_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class BehaviorNotesScreen extends StatefulWidget {
  const BehaviorNotesScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<BehaviorNotesScreen> createState() => _BehaviorNotesScreenState();
}

class _BehaviorNotesScreenState extends State<BehaviorNotesScreen> {
  final BehaviorNotesApiService _apiService = BehaviorNotesApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<BehaviorNoteItem> _items = const <BehaviorNoteItem>[];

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
      final items = await _apiService.fetchNotes(token: widget.token);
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
        _errorMessage = AppLocalizations.of(context).behaviorNotesLoadError;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.behaviorNotesTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return AppStateView(
        icon: Icons.description_outlined,
        title: l10n.behaviorNotesTitle,
        message: l10n.behaviorNotesLoadingMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.behaviorNotesTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }

    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.sentiment_satisfied_outlined,
        title: l10n.behaviorNotesTitle,
        message: l10n.behaviorNotesEmptyMessage,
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.studentName, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text('${item.type} • ${item.dateLabel}', style: Theme.of(context).textTheme.bodySmall),
                  if (item.classroomName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(item.classroomName, style: Theme.of(context).textTheme.bodySmall),
                    ),
                  const SizedBox(height: 10),
                  Text(item.description, style: Theme.of(context).textTheme.bodyMedium),
                  if (item.author.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(item.author, style: Theme.of(context).textTheme.labelMedium),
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
