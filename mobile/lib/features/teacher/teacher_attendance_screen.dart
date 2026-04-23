import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/models/teacher_attendance.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/teacher_attendance_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  final TeacherAttendanceApiService _apiService =
      TeacherAttendanceApiService(apiClient: ApiClient());

  bool _isMetaLoading = true;
  bool _isRegisterLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  TeacherAttendanceMeta? _meta;
  TeacherAttendanceRegister? _register;
  int? _selectedClassroomId;
  DateTime _selectedDate = DateTime.now();
  List<TeacherAttendanceStudent> _students = const <TeacherAttendanceStudent>[];

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _isMetaLoading = true;
      _errorMessage = null;
    });

    try {
      final meta = await _apiService.fetchMeta(token: widget.token);
      if (!mounted) {
        return;
      }

      final int? defaultClassroomId = meta.classrooms.isNotEmpty ? meta.classrooms.first.id : null;
      setState(() {
        _meta = meta;
        _selectedDate = meta.defaultDate;
        _selectedClassroomId = defaultClassroomId;
        _isMetaLoading = false;
      });

      if (defaultClassroomId != null) {
        await _loadRegister();
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isMetaLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Unable to load attendance workspace.';
        _isMetaLoading = false;
      });
    }
  }

  Future<void> _loadRegister() async {
    final int? classroomId = _selectedClassroomId;
    if (classroomId == null || classroomId <= 0) {
      return;
    }

    setState(() {
      _isRegisterLoading = true;
      _errorMessage = null;
    });

    try {
      final register = await _apiService.fetchRegister(
        token: widget.token,
        classroomId: classroomId,
        date: _selectedDate,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _register = register;
        _students = register.students;
        _isRegisterLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isRegisterLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Unable to load attendance register.';
        _isRegisterLoading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDate = picked;
    });
    await _loadRegister();
  }

  void _markAllPresent() {
    setState(() {
      _students = _students
          .map((TeacherAttendanceStudent student) => student.copyWith(status: 'present'))
          .toList();
    });
  }

  void _updateStudentStatus(int studentId, String status) {
    setState(() {
      _students = _students.map((TeacherAttendanceStudent student) {
        if (student.id != studentId) {
          return student;
        }

        return student.copyWith(status: status);
      }).toList();
    });
  }

  void _updateStudentNote(int studentId, String note) {
    setState(() {
      _students = _students.map((TeacherAttendanceStudent student) {
        if (student.id != studentId) {
          return student;
        }

        return student.copyWith(note: note);
      }).toList();
    });
  }

  Future<void> _save() async {
    final int? classroomId = _selectedClassroomId;
    if (classroomId == null || _students.isEmpty) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _apiService.saveRegister(
        token: widget.token,
        classroomId: classroomId,
        date: _selectedDate,
        attendance: <int, Map<String, String>>{
          for (final TeacherAttendanceStudent student in _students)
            student.id: <String, String>{
              'status': student.status,
              'note': student.note,
            },
        },
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved successfully.')),
      );

      await _loadRegister();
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
        const SnackBar(content: Text('Unable to save attendance right now.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual Attendance'),
      ),
      body: _buildBody(l10n),
      bottomNavigationBar: _students.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.md),
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_register?.hasExistingRecords == true ? 'Update attendance' : 'Save attendance'),
              ),
            ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isMetaLoading) {
      return AppStateView(
        icon: Icons.fact_check_outlined,
        title: 'Manual Attendance',
        message: l10n.loading,
      );
    }

    if (_errorMessage != null && _meta == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Manual Attendance',
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadMeta,
      );
    }

    final TeacherAttendanceMeta? meta = _meta;
    if (meta == null || meta.classrooms.isEmpty) {
      return const AppStateView(
        icon: Icons.class_outlined,
        title: 'Manual Attendance',
        message: 'No assigned classrooms are available for this teacher.',
      );
    }

    final TeacherAttendanceSummary? summary = _register?.summary;
    final DateFormat timestamp = DateFormat('dd/MM/yyyy HH:mm');

    return RefreshIndicator(
      onRefresh: _loadRegister,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Manual Attendance', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Load a classroom register, mark attendance quickly, and save updates to the live platform.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<int>(
                    value: _selectedClassroomId,
                    decoration: const InputDecoration(
                      labelText: 'Classroom',
                    ),
                    items: meta.classrooms
                        .map(
                          (TeacherAttendanceClassroom classroom) => DropdownMenuItem<int>(
                            value: classroom.id,
                            child: Text(classroom.label),
                          ),
                        )
                        .toList(),
                    onChanged: (int? value) async {
                      setState(() {
                        _selectedClassroomId = value;
                      });
                      await _loadRegister();
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                      ),
                      child: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _students.isEmpty ? null : _markAllPresent,
                          icon: const Icon(Icons.done_all_rounded),
                          label: const Text('Tout le monde present'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.tonalIcon(
                        onPressed: _isRegisterLoading ? null : _loadRegister,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reload'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (summary != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                _SummaryChip(label: 'Students', value: '${summary.total}'),
                _SummaryChip(label: 'Present', value: '${summary.present}'),
                _SummaryChip(label: 'Absent', value: '${summary.absent}'),
                _SummaryChip(label: 'Late', value: '${summary.late}'),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (_isRegisterLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(_errorMessage!),
              ),
            )
          else if (_students.isEmpty)
            const AppStateView(
              icon: Icons.group_outlined,
              title: 'Register',
              message: 'No students were found for this classroom on the selected date.',
            )
          else
            ..._students.map(
              (TeacherAttendanceStudent student) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(student.name, style: Theme.of(context).textTheme.titleMedium),
                        if (student.updatedAt != null) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            'Last update: ${timestamp.format(student.updatedAt!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const <String>['present', 'absent', 'late'].map((String value) {
                            final bool selected = student.status == value;
                            return ChoiceChip(
                              label: Text(_statusLabel(value)),
                              selected: selected,
                              onSelected: (_) => _updateStudentStatus(student.id, value),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          key: ValueKey<String>('note-${student.id}-${student.note}'),
                          initialValue: student.note,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Note',
                            hintText: 'Optional note for absence, late arrival, or context',
                          ),
                          onChanged: (String value) => _updateStudentNote(student.id, value),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _statusLabel(String value) {
    switch (value) {
      case 'absent':
        return 'Absent';
      case 'late':
        return 'Late';
      default:
        return 'Present';
    }
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
