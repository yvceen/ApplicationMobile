import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/homework/homework_unread_controller.dart';
import 'package:mobile/models/homework_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/homework_attachment_service.dart';
import 'package:mobile/services/homework_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class HomeworkDetailScreen extends StatefulWidget {
  const HomeworkDetailScreen({
    super.key,
    required this.token,
    required this.homeworkId,
    this.initialItem,
  });

  final String token;
  final int homeworkId;
  final HomeworkItem? initialItem;

  @override
  State<HomeworkDetailScreen> createState() => _HomeworkDetailScreenState();
}

class _HomeworkDetailScreenState extends State<HomeworkDetailScreen> {
  final HomeworkApiService _homeworkApiService = HomeworkApiService(apiClient: ApiClient());
  final HomeworkAttachmentService _attachmentService = HomeworkAttachmentService();

  bool _isLoading = true;
  bool _isOpeningAttachment = false;
  String? _errorMessage;
  HomeworkItem? _item;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    _isLoading = widget.initialItem == null;
    _loadHomework();
  }

  Future<void> _loadHomework() async {
    try {
      final item = await _homeworkApiService.fetchHomework(
        token: widget.token,
        homeworkId: widget.homeworkId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _item = item;
        _isLoading = false;
        _errorMessage = null;
      });

      try {
        await _homeworkApiService.markHomeworkRead(
          token: widget.token,
          homeworkId: widget.homeworkId,
        );
        HomeworkUnreadController.instance.refresh(token: widget.token);
      } catch (_) {
        // Keep the detail screen usable even if unread tracking fails.
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _errorMessage = error.statusCode == 404
            ? l10n.homeworkUnavailableMessage
            : error.message;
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
        title: Text(l10n.homeworkDetailTitle),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _item == null) {
      return AppStateView(
        icon: Icons.assignment_outlined,
        title: l10n.homeworkDetailTitle,
        message: l10n.loadingMessagesMessage,
      );
    }

    if (_errorMessage != null && _item == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.homeworkDetailTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadHomework,
      );
    }

    final item = _item;
    if (item == null) {
      return AppStateView(
        icon: Icons.assignment_late_outlined,
        title: l10n.homeworkDetailTitle,
        message: l10n.homeworkUnableToLoad,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadHomework,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      if (item.classroomName.isNotEmpty) _InfoChip(label: item.classroomName),
                      if (item.statusLabel.isNotEmpty) _InfoChip(label: item.statusLabel),
                      if (item.dueAt != null) _InfoChip(label: '${l10n.homeworkDueDate}: ${_formatDate(item.dueAt!)}'),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _InfoRow(label: l10n.homeworkTeacher, value: item.teacherName),
                  if ((item.subjectName ?? '').isNotEmpty)
                    _InfoRow(label: l10n.homeworkSubject, value: item.subjectName!),
                  _InfoRow(label: l10n.homeworkClassroom, value: item.classroomName),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.homeworkInstructions, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.description.isNotEmpty ? item.description : l10n.homeworkNoDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          if (item.affectedChildren.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.homeworkAffectedChildren, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    ...item.affectedChildren.map((String child) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(child, style: Theme.of(context).textTheme.bodyMedium),
                        )),
                  ],
                ),
              ),
            ),
          ],
          if (item.attachments.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(l10n.homeworkAttachments, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    ...item.attachments.map((HomeworkAttachmentItem attachment) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.attach_file_rounded),
                          title: Text(attachment.name),
                          subtitle: Text(
                            [attachment.mime, if (attachment.size > 0) '${attachment.size} B']
                                .where((String value) => value.isNotEmpty)
                                .join(' | '),
                          ),
                          trailing: _isOpeningAttachment
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.open_in_new_rounded),
                          onTap: attachment.downloadPath.isEmpty
                              ? null
                              : () => _openAttachment(attachment),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openAttachment(HomeworkAttachmentItem attachment) async {
    setState(() {
      _isOpeningAttachment = true;
    });

    try {
      await _attachmentService.openAttachment(
        token: widget.token,
        attachment: attachment,
      );
    } catch (_) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.homeworkUnableToLoad)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningAttachment = false;
        });
      }
    }
  }

  static String _formatDate(DateTime value) {
    final dd = value.day.toString().padLeft(2, '0');
    final mm = value.month.toString().padLeft(2, '0');
    final yyyy = value.year.toString();
    return '$dd/$mm/$yyyy';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
