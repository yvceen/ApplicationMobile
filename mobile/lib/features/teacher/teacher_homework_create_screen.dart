import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/models/homework_item.dart';
import 'package:mobile/models/teacher_homework_compose.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/teacher_homework_api_service.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class TeacherHomeworkCreateScreen extends StatefulWidget {
  const TeacherHomeworkCreateScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<TeacherHomeworkCreateScreen> createState() => _TeacherHomeworkCreateScreenState();
}

class _TeacherHomeworkCreateScreenState extends State<TeacherHomeworkCreateScreen> {
  final TeacherHomeworkApiService _apiService =
      TeacherHomeworkApiService(apiClient: ApiClient());
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  TeacherHomeworkComposeMeta? _meta;
  int? _selectedClassroomId;
  int? _selectedSubjectId;
  DateTime? _dueAt;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meta = await _apiService.fetchMeta(token: widget.token);
      if (!mounted) {
        return;
      }

      setState(() {
        _meta = meta;
        _selectedClassroomId = meta.classrooms.isNotEmpty ? meta.classrooms.first.id : null;
        _selectedSubjectId = null;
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
        _errorMessage = 'Unable to load homework form.';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickDueDate() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _dueAt ?? now.add(const Duration(days: 1));
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt ?? initial),
    );
    if (time == null) {
      return;
    }

    setState(() {
      _dueAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    final int? classroomId = _selectedClassroomId;
    final String title = _titleController.text.trim();
    if (classroomId == null || title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Classroom and title are required.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final HomeworkItem item = await _apiService.createHomework(
        token: widget.token,
        classroomId: classroomId,
        subjectId: _selectedSubjectId,
        title: title,
        description: _descriptionController.text.trim(),
        dueAt: _dueAt,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Homework submitted successfully.')),
      );
      Navigator.of(context).pop<HomeworkItem>(item);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to submit homework right now.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Homework'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppStateView(
        icon: Icons.assignment_outlined,
        title: 'Create Homework',
        message: 'Loading homework form...',
      );
    }

    if (_errorMessage != null && _meta == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Create Homework',
        message: _errorMessage!,
        actionLabel: 'Retry',
        onAction: _loadMeta,
      );
    }

    final TeacherHomeworkComposeMeta? meta = _meta;
    if (meta == null || meta.classrooms.isEmpty) {
      return const AppStateView(
        icon: Icons.class_outlined,
        title: 'Create Homework',
        message: 'No assigned classrooms are available for this teacher.',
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
                Text('Create Homework', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Publish homework to the real school platform using your assigned classroom and subject data.',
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
                DropdownButtonFormField<int>(
                  value: _selectedClassroomId,
                  decoration: const InputDecoration(labelText: 'Classroom'),
                  items: meta.classrooms
                      .map(
                        (TeacherHomeworkOption classroom) => DropdownMenuItem<int>(
                          value: classroom.id,
                          child: Text(classroom.label),
                        ),
                      )
                      .toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (int? value) {
                          setState(() {
                            _selectedClassroomId = value;
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int?>(
                  value: _selectedSubjectId,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: <DropdownMenuItem<int?>>[
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('No subject'),
                    ),
                    ...meta.subjects.map(
                      (TeacherHomeworkOption subject) => DropdownMenuItem<int?>(
                        value: subject.id,
                        child: Text(subject.name),
                      ),
                    ),
                  ],
                  onChanged: _isSubmitting
                      ? null
                      : (int? value) {
                          setState(() {
                            _selectedSubjectId = value;
                          });
                        },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  hintText: 'Homework title',
                  enabled: !_isSubmitting,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 5,
                  maxLines: 8,
                  enabled: !_isSubmitting,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Instructions, expected work, and any extra context',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                InkWell(
                  onTap: _isSubmitting ? null : _pickDueDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Due date'),
                    child: Text(
                      _dueAt == null
                          ? 'No due date selected'
                          : DateFormat('dd/MM/yyyy HH:mm').format(_dueAt!),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    meta.attachmentsSupported
                        ? 'Attachments are supported on this device.'
                        : 'Attachments are not enabled in the current mobile flow. Homework still uses the real backend and moderation pipeline.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Text('Submit Homework'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
