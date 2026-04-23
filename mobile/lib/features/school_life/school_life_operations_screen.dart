import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/school_life/attendance_scan_screen.dart';
import 'package:mobile/models/school_life_overview.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/school_life_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:mobile/widgets/dashboard/section_title.dart';
import 'package:mobile/widgets/dashboard/summary_card.dart';

class SchoolLifeOperationsScreen extends StatefulWidget {
  const SchoolLifeOperationsScreen({
    super.key,
    required this.token,
  });

  final String token;

  @override
  State<SchoolLifeOperationsScreen> createState() => _SchoolLifeOperationsScreenState();
}

class _SchoolLifeOperationsScreenState extends State<SchoolLifeOperationsScreen> {
  final SchoolLifeApiService _schoolLifeApiService =
      SchoolLifeApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  SchoolLifeOverview? _overview;

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  Future<void> _loadOverview() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final overview = await _schoolLifeApiService.fetchOverview(token: widget.token);
      if (!mounted) {
        return;
      }
      setState(() {
        _overview = overview;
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
        _errorMessage = l10n.unableToLoadWorkspace;
        _isLoading = false;
      });
    }
  }

  Future<void> _transitionPickup(SchoolLifePickupRequest request, String action) async {
    try {
      await _schoolLifeApiService.transitionPickup(
        token: widget.token,
        pickupRequestId: request.id,
        action: action,
      );
      await _loadOverview();
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.schoolLifeOperations),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _overview == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _overview == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.schoolLifeOperations,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadOverview,
      );
    }

    final overview = _overview;
    if (overview == null) {
      return AppStateView(
        icon: Icons.manage_accounts_outlined,
        title: l10n.schoolLifeOperations,
        message: l10n.schoolLifeOperationsSubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOverview,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            l10n.schoolLifeOperations,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.schoolLifeOperationsSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.14,
            children: [
              SummaryCard(
                title: l10n.presentTodayLabel,
                value: overview.summary.presentToday.toString(),
                icon: Icons.check_circle_outline_rounded,
              ),
              SummaryCard(
                title: l10n.absentTodayLabel,
                value: overview.summary.absentToday.toString(),
                icon: Icons.error_outline_rounded,
              ),
              SummaryCard(
                title: l10n.lateTodayLabel,
                value: overview.summary.lateToday.toString(),
                icon: Icons.schedule_rounded,
              ),
              SummaryCard(
                title: l10n.pendingPickupsLabel,
                value: overview.summary.pendingPickups.toString(),
                icon: Icons.local_taxi_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    title: l10n.scanAttendance,
                    subtitle: l10n.scanAttendanceSubtitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AttendanceScanScreen(
                              token: widget.token,
                              initialRecords: overview.recentScans,
                            ),
                          ),
                        );
                        if (!context.mounted) {
                          return;
                        }
                        await _loadOverview();
                      },
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(l10n.scanAttendance),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _OperationsSection(
            title: l10n.pickupRequestsTitle,
            subtitle: l10n.pickupRequestsSubtitle,
            child: overview.pickupRequests.isEmpty
                ? AppStateView(
                    icon: Icons.local_taxi_outlined,
                    title: l10n.pickupRequestsTitle,
                    message: l10n.pickupRequestsSubtitle,
                  )
                : Column(
                    children: overview.pickupRequests
                        .map(
                          (SchoolLifePickupRequest item) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: _PickupRequestCard(
                              request: item,
                              onAction: (String action) => _transitionPickup(item, action),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _OperationsSection(
            title: l10n.behaviorFollowUpTitle,
            subtitle: l10n.behaviorFollowUpSubtitle,
            child: overview.behaviors.isEmpty
                ? AppStateView(
                    icon: Icons.assignment_outlined,
                    title: l10n.behaviorFollowUpTitle,
                    message: l10n.behaviorFollowUpSubtitle,
                  )
                : Column(
                    children: overview.behaviors
                        .map(
                          (SchoolLifeBehaviorItem item) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: _BehaviorCard(item: item),
                          ),
                        )
                        .toList(),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _OperationsSection(
            title: l10n.studentsFollowUpTitle,
            subtitle: l10n.studentsFollowUpSubtitle,
            child: overview.studentsFollowUp.isEmpty
                ? AppStateView(
                    icon: Icons.school_outlined,
                    title: l10n.studentsFollowUpTitle,
                    message: l10n.studentsFollowUpSubtitle,
                  )
                : Column(
                    children: overview.studentsFollowUp
                        .map(
                          (SchoolLifeStudentFollowUp item) => Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: _StudentFollowUpCard(item: item),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OperationsSection extends StatelessWidget {
  const _OperationsSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: title, subtitle: subtitle),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

class _PickupRequestCard extends StatelessWidget {
  const _PickupRequestCard({
    required this.request,
    required this.onAction,
  });

  final SchoolLifePickupRequest request;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canApprove = request.status == 'pending';
    final canComplete = request.status == 'approved';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.studentName, style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        '${request.classroomName} • ${request.parentName}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.backendText(request.statusLabel),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${request.requestedPickupLabel} • ${request.parentPhone}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (request.decisionNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(request.decisionNote, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (canApprove)
                  OutlinedButton(
                    onPressed: () => onAction('approve'),
                    child: Text(l10n.approve),
                  ),
                if (canApprove)
                  OutlinedButton(
                    onPressed: () => onAction('reject'),
                    child: Text(l10n.reject),
                  ),
                if (canComplete)
                  FilledButton(
                    onPressed: () => onAction('complete'),
                    child: Text(l10n.complete),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BehaviorCard extends StatelessWidget {
  const _BehaviorCard({required this.item});

  final SchoolLifeBehaviorItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceMuted,
          child: const Icon(Icons.assignment_outlined, color: AppColors.primary),
        ),
        title: Text(item.studentName),
        subtitle: Text(
          '${l10n.backendText(item.typeLabel)} • ${item.classroomName}\n${l10n.backendText(item.description)}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(item.date, style: Theme.of(context).textTheme.labelMedium),
            if (item.author.isNotEmpty)
              Text(item.author, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StudentFollowUpCard extends StatelessWidget {
  const _StudentFollowUpCard({required this.item});

  final SchoolLifeStudentFollowUp item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              '${item.classroomName} • ${item.parentName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _MetricBadge(label: l10n.absencesLabel, value: item.absencesCount.toString()),
                _MetricBadge(label: l10n.lateTodayLabel, value: item.lateCount.toString()),
                _MetricBadge(label: l10n.behaviorLabel, value: item.behaviorsCount.toString()),
                _MetricBadge(label: l10n.gradesLabel, value: item.gradesCount.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}
