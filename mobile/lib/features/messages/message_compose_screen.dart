import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/messages/message_thread_screen.dart';
import 'package:mobile/features/messages/message_unread_controller.dart';
import 'package:mobile/models/message_compose.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/messages_api_service.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class MessageComposeScreen extends StatefulWidget {
  const MessageComposeScreen({
    super.key,
    required this.token,
    required this.userRole,
  });

  final String token;
  final String userRole;

  @override
  State<MessageComposeScreen> createState() => _MessageComposeScreenState();
}

class _MessageComposeScreenState extends State<MessageComposeScreen> {
  final MessagesApiService _messagesApiService = MessagesApiService(apiClient: ApiClient());
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final Set<int> _selectedParentIds = <int>{};
  final Set<int> _selectedTeacherIds = <int>{};

  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  MessageComposeData? _composeData;
  int? _selectedClassroomId;
  int? _selectedRecipientId;

  bool get _isDirector => widget.userRole.trim().toLowerCase() == 'director';

  @override
  void initState() {
    super.initState();
    _loadComposeData();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _loadComposeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final composeData = await _messagesApiService.fetchComposeData(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _composeData = composeData;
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
      final l10n = AppLocalizations.of(context);

      setState(() {
        _errorMessage = l10n.messageComposeUnavailable;
        _isLoading = false;
      });
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final body = _bodyController.text.trim();
    if (body.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.messageComposeBodyValidation)),
      );
      return;
    }

    if (!_hasValidSelection()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.messageComposeRecipientValidation)),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final threadId = await _messagesApiService.createConversation(
        token: widget.token,
        subject: _subjectController.text.trim(),
        body: body,
        classroomId: _selectedClassroomId,
        parentIds: _selectedParentIds.toList(),
        teacherIds: _selectedTeacherIds.toList(),
        recipientId: _selectedRecipientId,
      );
      if (threadId <= 0) {
        throw ApiException(l10n.messageThreadUnavailable);
      }

      await MessageUnreadController.instance.refresh(token: widget.token);

      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      messenger.showSnackBar(
        SnackBar(content: Text(l10n.messageComposeSent)),
      );

      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MessageThreadScreen(
            token: widget.token,
            threadId: threadId,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }

      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  bool _hasValidSelection() {
    if (_selectedClassroomId != null && _selectedClassroomId! > 0) {
      return true;
    }
    if (_selectedRecipientId != null && _selectedRecipientId! > 0) {
      return true;
    }
    if (_selectedParentIds.isNotEmpty) {
      return true;
    }
    return _selectedTeacherIds.isNotEmpty;
  }

  void _selectClassroom(int id) {
    setState(() {
      _selectedClassroomId = _selectedClassroomId == id ? null : id;
      if (_selectedClassroomId != null) {
        _selectedParentIds.clear();
        _selectedTeacherIds.clear();
      }
    });
  }

  void _toggleParent(int id) {
    setState(() {
      _selectedClassroomId = null;
      if (_selectedParentIds.contains(id)) {
        _selectedParentIds.remove(id);
      } else {
        _selectedParentIds.add(id);
      }
    });
  }

  void _toggleTeacher(int id) {
    setState(() {
      _selectedClassroomId = null;
      if (_selectedTeacherIds.contains(id)) {
        _selectedTeacherIds.remove(id);
      } else {
        _selectedTeacherIds.add(id);
      }
    });
  }

  void _selectRecipient(int id) {
    setState(() {
      _selectedRecipientId = _selectedRecipientId == id ? null : id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.messageComposeTitle),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isDirector) {
      return AppStateView(
        icon: Icons.lock_outline_rounded,
        title: l10n.messageComposeTitle,
        message: l10n.messageComposeRoleUnavailable,
      );
    }

    if (_isLoading && _composeData == null) {
      return AppStateView(
        icon: Icons.edit_outlined,
        title: l10n.messageComposeTitle,
        message: l10n.messageComposeLoading,
      );
    }

    if (_errorMessage != null && _composeData == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.messageComposeTitle,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadComposeData,
      );
    }

    final composeData = _composeData;
    if (composeData == null || !composeData.canCompose) {
      return AppStateView(
        icon: Icons.mark_email_read_outlined,
        title: l10n.messageComposeUnavailable,
        message: l10n.messageComposeNoRecipients,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.messageComposeTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.messageComposeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: <Widget>[
                AppTextField(
                  controller: _subjectController,
                  label: l10n.messageComposeSubject,
                  hintText: l10n.messageComposeSubjectHint,
                  enabled: !_isSending,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _bodyController,
                  enabled: !_isSending,
                  minLines: 5,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l10n.messageComposeBody,
                    hintText: l10n.messageComposeBodyHint,
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (composeData.classrooms.isNotEmpty)
          _RecipientSection(
            title: l10n.messageComposeClassrooms,
            subtitle: l10n.messageComposeClassroomsSubtitle,
            recipients: composeData.classrooms,
            isSelected: (MessageComposeRecipient recipient) => _selectedClassroomId == recipient.id,
            onTap: (MessageComposeRecipient recipient) => _selectClassroom(recipient.id),
          ),
        if (composeData.parents.isNotEmpty) ...<Widget>[
          if (composeData.classrooms.isNotEmpty) const SizedBox(height: AppSpacing.md),
          _RecipientSection(
            title: l10n.messageComposeParents,
            subtitle: l10n.messageComposeParentsSubtitle,
            recipients: composeData.parents,
            isSelected: (MessageComposeRecipient recipient) => _selectedParentIds.contains(recipient.id),
            onTap: (MessageComposeRecipient recipient) => _toggleParent(recipient.id),
          ),
        ],
        if (composeData.teachers.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _RecipientSection(
            title: l10n.messageComposeStaff,
            subtitle: l10n.messageComposeStaffSubtitle,
            recipients: composeData.teachers,
            isSelected: (MessageComposeRecipient recipient) => _selectedTeacherIds.contains(recipient.id),
            onTap: (MessageComposeRecipient recipient) => _toggleTeacher(recipient.id),
          ),
        ],
        if (composeData.recipients.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _RecipientSection(
            title: l10n.messageComposeRecipients,
            subtitle: l10n.messageComposeRecipientsSubtitle,
            recipients: composeData.recipients,
            isSelected: (MessageComposeRecipient recipient) => _selectedRecipientId == recipient.id,
            onTap: (MessageComposeRecipient recipient) => _selectRecipient(recipient.id),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: _isSending ? null : _send,
          child: _isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : Text(l10n.messageComposeSend),
        ),
      ],
    );
  }
}

class _RecipientSection extends StatelessWidget {
  const _RecipientSection({
    required this.title,
    required this.subtitle,
    required this.recipients,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final List<MessageComposeRecipient> recipients;
  final bool Function(MessageComposeRecipient recipient) isSelected;
  final ValueChanged<MessageComposeRecipient> onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            ...recipients.map((MessageComposeRecipient recipient) {
              final selected = isSelected(recipient);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(recipient),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                      ),
                      color: selected
                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
                          : Theme.of(context).colorScheme.surface,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                recipient.name,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              if (recipient.meta.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  recipient.meta,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
