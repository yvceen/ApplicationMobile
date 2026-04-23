import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/appointment_item.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/appointments_api_service.dart';

class ParentAppointmentsScreen extends StatefulWidget {
  const ParentAppointmentsScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<ParentAppointmentsScreen> createState() => _ParentAppointmentsScreenState();
}

class _ParentAppointmentsScreenState extends State<ParentAppointmentsScreen> {
  final AppointmentsApiService _appointmentsApiService =
      AppointmentsApiService(apiClient: ApiClient());
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  List<AppointmentItem> _items = const <AppointmentItem>[];
  List<AppointmentChildOption> _children = const <AppointmentChildOption>[];
  DateTime? _scheduledAt;
  int? _selectedChildId;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final inbox = await _appointmentsApiService.fetchInbox(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = inbox.items;
        _children = inbox.children;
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
        _errorMessage = AppLocalizations.of(context).appointmentLoadError;
        _isLoading = false;
      });
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _scheduledAt ?? now.add(const Duration(days: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? initialDate),
    );
    if (time == null || !mounted) {
      return;
    }

    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim();
    if (title.isEmpty || _scheduledAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.appointmentValidationMessage)),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final created = await _appointmentsApiService.createAppointment(
        token: widget.token,
        title: title,
        scheduledAt: _scheduledAt!,
        message: _messageController.text,
        parentPhone: _phoneController.text,
        studentId: _selectedChildId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _items = <AppointmentItem>[created, ..._items];
        _isSubmitting = false;
        _titleController.clear();
        _messageController.clear();
        _phoneController.clear();
        _scheduledAt = null;
        _selectedChildId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.appointmentRequestSuccess)),
      );
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.appointmentSubmitError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentAppointmentsTitle),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.parentAppointmentsSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: l10n.appointmentTopicLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDateTime,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.appointmentPreferredDateLabel,
                        ),
                        child: Text(
                          _scheduledAt == null
                              ? l10n.appointmentPickDateHint
                              : dateFormat.format(_scheduledAt!),
                        ),
                      ),
                    ),
                    if (_children.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int?>(
                        value: _selectedChildId,
                        decoration: InputDecoration(
                          labelText: l10n.appointmentChildLabel,
                        ),
                        items: <DropdownMenuItem<int?>>[
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Text(l10n.appointmentNoSpecificChild),
                          ),
                          ..._children.map(
                            (AppointmentChildOption child) => DropdownMenuItem<int?>(
                              value: child.id,
                              child: Text(
                                child.classroom.isEmpty
                                    ? child.name
                                    : '${child.name} - ${child.classroom}',
                              ),
                            ),
                          ),
                        ],
                        onChanged: (int? value) {
                          setState(() {
                            _selectedChildId = value;
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: l10n.appointmentPhoneLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.appointmentDetailsLabel,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: Text(
                        _isSubmitting
                            ? l10n.loading
                            : l10n.appointmentRequestAction,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.appointmentHistoryTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: CircularProgressIndicator(),
              ))
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  _errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              )
            else if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l10n.appointmentNoHistory),
              )
            else
              ..._items.map((AppointmentItem item) {
                final Color badgeColor = _statusColor(theme, item.status);
                final String statusLabel = l10n.appointmentStatusLabel(item.status);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.title,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusLabel,
                                style: theme.textTheme.labelMedium?.copyWith(color: badgeColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.scheduledAt == null
                              ? l10n.appointmentPickDateHint
                              : dateFormat.format(item.scheduledAt!),
                        ),
                        if (item.student != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            item.student!.classroom.isEmpty
                                ? item.student!.name
                                : '${item.student!.name} - ${item.student!.classroom}',
                          ),
                        ],
                        if (item.message.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(item.message),
                        ],
                        if (item.adminNotes.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 10),
                          Text(
                            item.adminNotes,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ThemeData theme, String status) {
    switch (status) {
      case 'approved':
        return Colors.green.shade700;
      case 'completed':
        return Colors.blue.shade700;
      case 'rejected':
        return theme.colorScheme.error;
      default:
        return Colors.orange.shade700;
    }
  }
}
