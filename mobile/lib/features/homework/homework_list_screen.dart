import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/homework/homework_detail_screen.dart';
import 'package:mobile/features/homework/homework_unread_controller.dart';
import 'package:mobile/features/teacher/teacher_homework_create_screen.dart';
import 'package:mobile/models/homework_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/homework_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class HomeworkListScreen extends StatefulWidget {
  const HomeworkListScreen({
    super.key,
    required this.token,
    this.allowTeacherCreate = false,
  });

  final String token;
  final bool allowTeacherCreate;

  @override
  State<HomeworkListScreen> createState() => _HomeworkListScreenState();
}

class _HomeworkListScreenState extends State<HomeworkListScreen> {
  final HomeworkApiService _homeworkApiService = HomeworkApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  List<HomeworkItem> _items = const <HomeworkItem>[];
  _HomeworkFilter _filter = _HomeworkFilter.all;

  @override
  void initState() {
    super.initState();
    _loadHomeworks();
  }

  Future<void> _loadHomeworks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _homeworkApiService.fetchHomeworks(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = result.items;
        _isLoading = false;
      });
      HomeworkUnreadController.instance.refresh(token: widget.token);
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
        _errorMessage = l10n.homeworkUnableToLoad;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeworkHistoryTitle),
      ),
      body: _buildBody(l10n),
      floatingActionButton: widget.allowTeacherCreate
          ? FloatingActionButton.extended(
              onPressed: _openCreateHomework,
              icon: const Icon(Icons.add_task_outlined),
              label: const Text('Create'),
            )
          : null,
    );
  }

  Future<void> _openCreateHomework() async {
    final HomeworkItem? created = await Navigator.of(context).push<HomeworkItem>(
      MaterialPageRoute<HomeworkItem>(
        builder: (_) => TeacherHomeworkCreateScreen(token: widget.token),
      ),
    );

    if (!mounted || created == null) {
      return;
    }

    setState(() {
      _items = <HomeworkItem>[created, ..._items];
      _filter = _HomeworkFilter.all;
    });
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return AppStateView(
        icon: Icons.assignment_outlined,
        title: l10n.homeworkHistoryTitle,
        message: l10n.loadingAgendaMessage,
      );
    }

    if (_errorMessage != null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.homeworkHistoryTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadHomeworks,
      );
    }

    final filteredItems = _filteredItems();
    if (_items.isEmpty) {
      return AppStateView(
        icon: Icons.assignment_turned_in_outlined,
        title: l10n.homeworkEmptyTitle,
        message: l10n.homeworkEmptyMessage,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadHomeworks,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: filteredItems.length + 2,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.homeworkHistoryTitle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.homeworkHistorySubtitle, style: Theme.of(context).textTheme.bodyMedium),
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
                ChoiceChip(
                  label: Text(l10n.homeworkAllFilter),
                  selected: _filter == _HomeworkFilter.all,
                  onSelected: (_) => setState(() => _filter = _HomeworkFilter.all),
                ),
                ChoiceChip(
                  label: Text(l10n.homeworkPendingFilter),
                  selected: _filter == _HomeworkFilter.pending,
                  onSelected: (_) => setState(() => _filter = _HomeworkFilter.pending),
                ),
                ChoiceChip(
                  label: Text(l10n.homeworkRecentFilter),
                  selected: _filter == _HomeworkFilter.recent,
                  onSelected: (_) => setState(() => _filter = _HomeworkFilter.recent),
                ),
              ],
            );
          }

          final item = filteredItems[index - 2];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HomeworkDetailScreen(
                      token: widget.token,
                      homeworkId: item.id,
                      initialItem: item,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (item.classroomName.isNotEmpty) item.classroomName,
                        if (item.teacherName.isNotEmpty) item.teacherName,
                      ].join(' | '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (item.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                            if (item.dueAt != null)
                          _HomeworkChip(label: '${l10n.homeworkDueDate}: ${_formatDate(item.dueAt!)}'),
                        if (item.statusLabel.isNotEmpty) _HomeworkChip(label: item.statusLabel),
                        if ((item.subjectName ?? '').isNotEmpty) _HomeworkChip(label: item.subjectName!),
                        if (item.isNew) _HomeworkChip(label: l10n.newLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<HomeworkItem> _filteredItems() {
    switch (_filter) {
      case _HomeworkFilter.pending:
        return _items.where((HomeworkItem item) => item.isPending).toList();
      case _HomeworkFilter.recent:
        final DateTime threshold = DateTime.now().subtract(const Duration(days: 14));
        return _items.where((HomeworkItem item) {
          final DateTime? compare = item.dueAt ?? item.createdAt;
          return compare != null && compare.isAfter(threshold);
        }).toList();
      case _HomeworkFilter.all:
        return _items;
    }
  }

  static String _formatDate(DateTime value) {
    final dd = value.day.toString().padLeft(2, '0');
    final mm = value.month.toString().padLeft(2, '0');
    final yyyy = value.year.toString();
    return '$dd/$mm/$yyyy';
  }
}

enum _HomeworkFilter { all, pending, recent }

class _HomeworkChip extends StatelessWidget {
  const _HomeworkChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
