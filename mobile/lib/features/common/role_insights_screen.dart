import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/models/dashboard_data.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/dashboard_api_service.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:mobile/widgets/dashboard/section_title.dart';
import 'package:mobile/widgets/dashboard/summary_card.dart';

class RoleInsightsScreen extends StatefulWidget {
  const RoleInsightsScreen({
    super.key,
    required this.token,
    required this.role,
    required this.sectionKeys,
    this.includeChildren = false,
    this.includeStudent = false,
  });

  final String token;
  final String role;
  final List<String> sectionKeys;
  final bool includeChildren;
  final bool includeStudent;

  @override
  State<RoleInsightsScreen> createState() => _RoleInsightsScreenState();
}

class _RoleInsightsScreenState extends State<RoleInsightsScreen> {
  final DashboardApiService _dashboardApiService = DashboardApiService(apiClient: ApiClient());

  bool _isLoading = true;
  String? _errorMessage;
  DashboardData? _data;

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
      final data = await _dashboardApiService.fetchDashboard(token: widget.token);
      if (!mounted) {
        return;
      }
      setState(() {
        _data = data;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.roleInsightsTitle(widget.role)),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading && _data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _data == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.roleInsightsTitle(widget.role),
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    }

    final data = _data;
    if (data == null) {
      return AppStateView(
        icon: Icons.insights_outlined,
        title: l10n.roleInsightsTitle(widget.role),
        message: l10n.roleInsightsSubtitle(widget.role),
      );
    }

    final sections = data.sections
        .where((DashboardSection section) => widget.sectionKeys.contains(section.key))
        .toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.roleInsightsTitle(widget.role),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.roleInsightsSubtitle(widget.role),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.18,
            ),
            itemBuilder: (BuildContext context, int index) {
              final stat = data.stats[index];
              return SummaryCard(
                title: l10n.backendText(stat.label),
                value: stat.value,
                icon: _iconForKey(stat.iconKey),
                caption: l10n.backendText(stat.caption),
              );
            },
          ),
          if (widget.includeChildren && data.children.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(
              title: l10n.childrenSection,
              subtitle: l10n.childrenSectionSubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...data.children.map(_buildStudentCard),
          ],
          if (widget.includeStudent && data.student != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(
              title: l10n.studentProfileSection,
              subtitle: l10n.studentProfileSubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildStudentCard(data.student!),
          ],
          if (sections.isNotEmpty) const SizedBox(height: AppSpacing.lg),
          ...sections.map((DashboardSection section) => _buildSection(section, l10n)),
        ],
      ),
    );
  }

  Widget _buildStudentCard(DashboardChild child) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          leading: CircleAvatar(
            child: Text(_initials(child.name)),
          ),
          title: Text(child.name),
          subtitle: Text(
            <String>[
              if (child.classroom.isNotEmpty) child.classroom,
              if (child.attendanceStatus.isNotEmpty) l10n.backendText(child.attendanceStatus),
              if (child.averageGrade != null) '${child.averageGrade}%',
            ].join(' • '),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(DashboardSection section, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            title: l10n.dashboardSectionTitle(section.key, section.title),
            subtitle: l10n.dashboardSectionSubtitle(section.key, section.subtitle),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (section.items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l10n.dashboardSectionEmpty(section.key, section.emptyMessage)),
              ),
            )
          else
            ...section.items.map(
              (DashboardSectionItem item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      child: Icon(
                        _iconForKey(item.iconKey),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(item.title.isNotEmpty ? l10n.backendText(item.title) : l10n.sectionItemFallback),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (item.subtitle.isNotEmpty) Text(l10n.backendText(item.subtitle)),
                        if (item.metadata.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.backendText(item.metadata),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                    trailing: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 120),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          if (item.trailing.isNotEmpty)
                            Text(
                              l10n.backendText(item.trailing),
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          if (item.badge.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.backendText(item.badge),
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _initials(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) {
      return 'ME';
    }

    return parts.map((String part) => part[0].toUpperCase()).join();
  }

  static IconData _iconForKey(String key) {
    switch (key) {
      case 'family_restroom':
        return Icons.family_restroom_rounded;
      case 'check_circle':
        return Icons.check_circle_outline_rounded;
      case 'notifications_active':
        return Icons.notifications_active_outlined;
      case 'class':
        return Icons.class_outlined;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'grade':
        return Icons.grade_outlined;
      case 'payments':
        return Icons.payments_outlined;
      case 'error_outline':
        return Icons.error_outline_rounded;
      case 'schedule':
        return Icons.schedule_rounded;
      case 'local_taxi':
        return Icons.local_taxi_outlined;
      case 'history':
        return Icons.history_rounded;
      case 'assignment':
        return Icons.assignment_outlined;
      case 'calendar_month':
        return Icons.calendar_month_outlined;
      case 'menu_book':
        return Icons.menu_book_outlined;
      case 'checklist':
        return Icons.checklist_rounded;
      case 'domain':
        return Icons.domain_outlined;
      case 'group':
        return Icons.group_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'meeting_room':
        return Icons.meeting_room_outlined;
      default:
        return Icons.insights_outlined;
    }
  }
}
