import 'package:flutter/material.dart';
import 'package:mobile/core/controllers/app_settings_controller.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/agenda/agenda_screen.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/homework/homework_list_screen.dart';
import 'package:mobile/features/homework/homework_unread_controller.dart';
import 'package:mobile/features/messages/messages_inbox_screen.dart';
import 'package:mobile/features/messages/message_unread_controller.dart';
import 'package:mobile/features/notifications/notification_unread_controller.dart';
import 'package:mobile/features/notifications/notifications_screen.dart';
import 'package:mobile/features/profile/change_password_screen.dart';
import 'package:mobile/features/settings/settings_screen.dart';
import 'package:mobile/models/app_update_info.dart';
import 'package:mobile/models/app_notification_item.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/models/dashboard_data.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/app_permission_service.dart';
import 'package:mobile/services/dashboard_api_service.dart';
import 'package:mobile/services/update_prompt_service.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/widgets/branding/myedu_logo.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:mobile/widgets/dashboard/dashboard_agenda_preview.dart';
import 'package:mobile/widgets/dashboard/dashboard_header.dart';
import 'package:mobile/widgets/dashboard/quick_action_card.dart';
import 'package:mobile/widgets/dashboard/section_title.dart';
import 'package:mobile/widgets/dashboard/summary_card.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardQuickAction {
  const DashboardQuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class RoleDashboardScaffold extends StatefulWidget {
  const RoleDashboardScaffold({
    super.key,
    required this.title,
    required this.roleName,
    required this.user,
    required this.token,
    required this.authController,
    required this.isLoggingOut,
    required this.onLogout,
    this.dashboardTitle,
    this.dashboardSubtitle,
    this.dashboardBadge,
    this.supportsAgenda = false,
    this.agendaTitle,
    this.agendaEmptyMessage,
    this.quickActions = const <DashboardQuickAction>[],
  });

  final String title;
  final String roleName;
  final AppUser user;
  final String token;
  final AuthController authController;
  final bool isLoggingOut;
  final Future<void> Function() onLogout;
  final String? dashboardTitle;
  final String? dashboardSubtitle;
  final String? dashboardBadge;
  final bool supportsAgenda;
  final String? agendaTitle;
  final String? agendaEmptyMessage;
  final List<DashboardQuickAction> quickActions;

  @override
  State<RoleDashboardScaffold> createState() => _RoleDashboardScaffoldState();
}

class _RoleDashboardScaffoldState extends State<RoleDashboardScaffold> {
  final DashboardApiService _dashboardApiService = DashboardApiService(apiClient: ApiClient());
  final UpdatePromptService _updatePromptService = UpdatePromptService();

  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isShowingPermissionSheet = false;
  String? _errorMessage;
  DashboardData? _dashboardData;
  AppUpdateDecision? _appUpdateDecision;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _refreshMessageUnreadCount();
    _refreshHomeworkUnreadCount();
  }

  @override
  void didUpdateWidget(covariant RoleDashboardScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token || oldWidget.user.role != widget.user.role) {
      _refreshMessageUnreadCount();
      _refreshHomeworkUnreadCount();
    }
  }

  Future<void> _loadDashboard() async {
    if (widget.token.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = AppLocalizations.of(context).sessionUnavailable;
      });
      return;
    }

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
        _dashboardData = data;
        _isLoading = false;
      });
      _schedulePermissionOnboarding();
      _syncAppUpdateDecision(data.appUpdate);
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

  Future<void> _syncAppUpdateDecision(AppUpdateInfo? config) async {
    final decision = await _updatePromptService.evaluate(config);
    if (!mounted) {
      return;
    }

    setState(() {
      _appUpdateDecision = decision;
    });

    if (decision == null || decision.state == AppUpdateState.current || decision.isRequired) {
      ScaffoldMessenger.of(context).clearMaterialBanners();
      return;
    }

    final latestVersion = decision.config.latestVersion.trim();
    if (latestVersion.isEmpty ||
        UpdatePromptService.dismissedOptionalVersions.contains(latestVersion)) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        content: Text(
          decision.config.updateMessage.trim().isNotEmpty
              ? decision.config.updateMessage.trim()
              : l10n.updateAvailableMessage,
        ),
        leading: const Icon(Icons.system_update_alt_rounded),
        actions: <Widget>[
          if (decision.config.updateUrl.trim().isNotEmpty)
            TextButton(
              onPressed: () async {
                await _openUpdateUrl(decision.config.updateUrl.trim());
              },
              child: Text(l10n.updateNow),
            ),
          TextButton(
            onPressed: () {
              if (latestVersion.isNotEmpty) {
                UpdatePromptService.dismissedOptionalVersions.add(latestVersion);
              }
              messenger.hideCurrentMaterialBanner();
            },
            child: Text(l10n.updateLater),
          ),
        ],
      ),
    );
  }

  Future<void> _openUpdateUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).updateLinkUnavailable)),
    );
  }

  void _refreshMessageUnreadCount() {
    if (_supportsMessagesForRole(widget.user.role) && widget.token.isNotEmpty) {
      MessageUnreadController.instance.refresh(token: widget.token);
      return;
    }

    MessageUnreadController.instance.clear();
  }

  void _refreshHomeworkUnreadCount() {
    if (_supportsHomeworkForRole(widget.user.role) && widget.token.isNotEmpty) {
      HomeworkUnreadController.instance.refresh(token: widget.token);
      return;
    }

    HomeworkUnreadController.instance.clear();
  }

  void _schedulePermissionOnboarding() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowPermissionOnboarding();
    });
  }

  Future<void> _maybeShowPermissionOnboarding() async {
    if (!mounted || _isShowingPermissionSheet) {
      return;
    }

    final settings = AppSettingsController.instance;
    final notificationStatus = await AppPermissionService.notificationStatus();
    final cameraStatus = await AppPermissionService.cameraStatus();
    final bool askNotifications = !settings.notificationPromptSeen &&
        !AppPermissionService.isGranted(notificationStatus);
    final bool askCamera = _supportsScanPermissionPrompt(widget.user.role) &&
        !settings.cameraPromptSeen &&
        !AppPermissionService.isGranted(cameraStatus);

    if (!askNotifications && !askCamera) {
      return;
    }

    if (askNotifications) {
      await settings.markNotificationPromptSeen();
    }
    if (askCamera) {
      await settings.markCameraPromptSeen();
    }

    if (!mounted) {
      return;
    }

    _isShowingPermissionSheet = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return _PermissionOnboardingSheet(
          askNotifications: askNotifications,
          askCamera: askCamera,
          onRequestNotifications: () async {
            final bool granted = await AppPermissionService.requestNotifications();
            await settings.setNotificationsEnabled(granted);
          },
          onRequestCamera: () async {
            final status = await AppPermissionService.requestCamera();
            if (AppPermissionService.isPermanentlyDenied(status)) {
              await AppPermissionService.openSettings();
            }
          },
        );
      },
    );
    _isShowingPermissionSheet = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: NotificationUnreadController.instance,
      builder: (BuildContext context, _) {
        final notificationUnreadCount = NotificationUnreadController.instance.unreadCount;
        final hasRequiredUpdate = _appUpdateDecision?.isRequired == true;

        return Scaffold(
          appBar: AppBar(
            title: _currentIndex == 0
                ? const MyEduLogo(size: 36, compact: true)
                : Text(_titleForTab(l10n)),
            actions: [
              if (_supportsHomeworkForRole(widget.user.role) && widget.token.isNotEmpty)
                AnimatedBuilder(
                  animation: HomeworkUnreadController.instance,
                  builder: (BuildContext context, _) {
                    final unreadCount = HomeworkUnreadController.instance.unreadCount;
                    return IconButton(
                      tooltip: l10n.homeworkHistoryTitle,
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          const Icon(Icons.assignment_outlined),
                          if (unreadCount > 0)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0.84, end: 1),
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.elasticOut,
                                builder: (BuildContext context, double scale, _) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.secondary,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      constraints: const BoxConstraints(minWidth: 18),
                                      child: Text(
                                        unreadCount > 99 ? '99+' : '$unreadCount',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                              color: Theme.of(context).colorScheme.onSecondary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HomeworkListScreen(
                              token: widget.token,
                              allowTeacherCreate: widget.user.role.trim().toLowerCase() == 'teacher',
                            ),
                          ),
                        );
                        if (!context.mounted) {
                          return;
                        }
                        _refreshHomeworkUnreadCount();
                      },
                    );
                  },
                ),
              if (_supportsMessagesForRole(widget.user.role) && widget.token.isNotEmpty)
                AnimatedBuilder(
                  animation: MessageUnreadController.instance,
                  builder: (BuildContext context, _) {
                    final unreadCount = MessageUnreadController.instance.unreadCount;
                    return IconButton(
                      tooltip: l10n.messages,
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          const Icon(Icons.forum_outlined),
                          if (unreadCount > 0)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(begin: 0.84, end: 1),
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.elasticOut,
                                builder: (BuildContext context, double scale, _) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.error,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      constraints: const BoxConstraints(minWidth: 18),
                                      child: Text(
                                        unreadCount > 99 ? '99+' : '$unreadCount',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                              color: Theme.of(context).colorScheme.onError,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MessagesInboxScreen(
                              token: widget.token,
                              userRole: widget.user.role,
                            ),
                          ),
                        );
                        if (!context.mounted) {
                          return;
                        }
                        _refreshMessageUnreadCount();
                      },
                    );
                  },
                ),
              const AppShellActions(showSettings: false),
              PopupMenuButton<String>(
                tooltip: l10n.settings,
                icon: const Icon(Icons.more_horiz_rounded),
                onSelected: (String value) async {
                  if (value == 'settings') {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                    return;
                  }

                  if (value == 'logout') {
                    await widget.onLogout();
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'settings',
                    child: Text(l10n.settings),
                  ),
                  PopupMenuItem<String>(
                    value: 'logout',
                    enabled: !widget.isLoggingOut,
                    child: Text(l10n.logout),
                  ),
                ],
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: hasRequiredUpdate
                ? _buildRequiredUpdateGate(l10n, _appUpdateDecision!)
                : _buildCurrentTab(),
          ),
          bottomNavigationBar: hasRequiredUpdate
              ? null
              : SafeArea(
            minimum: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colorScheme.outlineVariant),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.08,
                    ),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: NavigationBar(
                backgroundColor: Colors.transparent,
                selectedIndex: _currentIndex,
                onDestinationSelected: (int index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                destinations: <NavigationDestination>[
                  NavigationDestination(
                    icon: const Icon(Icons.dashboard_outlined),
                    selectedIcon: const Icon(Icons.dashboard_rounded),
                    label: l10n.dashboard,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month_rounded),
                    label: l10n.agenda,
                  ),
                  NavigationDestination(
                    icon: _notificationNavIcon(notificationUnreadCount, selected: false),
                    selectedIcon: _notificationNavIcon(notificationUnreadCount, selected: true),
                    label: l10n.notifications,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline_rounded),
                    selectedIcon: const Icon(Icons.person_rounded),
                    label: l10n.profile,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequiredUpdateGate(AppLocalizations l10n, AppUpdateDecision decision) {
    return AppStateView(
      icon: Icons.system_security_update_warning_rounded,
      title: l10n.updateRequiredTitle,
      message: decision.config.updateMessage.trim().isNotEmpty
          ? decision.config.updateMessage.trim()
          : l10n.updateRequiredMessage,
      actionLabel: decision.config.updateUrl.trim().isNotEmpty ? l10n.updateNow : l10n.refresh,
      onAction: decision.config.updateUrl.trim().isNotEmpty
          ? () => _openUpdateUrl(decision.config.updateUrl.trim())
          : _loadDashboard,
    );
  }

  String _titleForTab(AppLocalizations l10n) {
    switch (_currentIndex) {
      case 1:
        return widget.agendaTitle ?? l10n.agenda;
      case 2:
        return l10n.notifications;
      case 3:
        return l10n.profile;
      case 0:
      default:
        return widget.title;
    }
  }

  Widget _buildCurrentTab() {
    final l10n = AppLocalizations.of(context);
    switch (_currentIndex) {
      case 1:
        if (!widget.supportsAgenda) {
          return _buildAgendaUnavailable(l10n);
        }
        return AgendaScreen(
          title: widget.agendaTitle ?? l10n.agenda,
          emptyMessage: widget.agendaEmptyMessage ?? l10n.agendaEmptyTitle,
          token: widget.token,
          embedded: true,
        );
      case 2:
        return NotificationsScreen(token: widget.token, embedded: true);
      case 3:
        return _buildProfileTab(l10n);
      case 0:
      default:
        return _buildDashboardTab();
    }
  }

  Widget _buildDashboardTab() {
    final l10n = AppLocalizations.of(context);
    if (_isLoading && _dashboardData == null) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const <Widget>[
          _DashboardSkeleton(height: 188),
          SizedBox(height: AppSpacing.lg),
          _DashboardSkeleton(height: 120),
          SizedBox(height: AppSpacing.md),
          _DashboardSkeleton(height: 120),
        ],
      );
    }

    if (_errorMessage != null && _dashboardData == null) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        title: l10n.unableToLoadDashboard,
        message: _errorMessage!,
        actionLabel: l10n.retry,
        onAction: _loadDashboard,
      );
    }

    final data = _dashboardData;
    if (data == null) {
      return AppStateView(
        icon: Icons.dashboard_customize_outlined,
        title: l10n.dashboardUnavailable,
        message: l10n.dashboardUnavailableMessage,
        actionLabel: l10n.refresh,
        onAction: _loadDashboard,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _AnimatedDashboardSection(
            delayIndex: 0,
            child: DashboardHeader(
              title: widget.dashboardTitle ?? _defaultDashboardTitle(data.profile),
              subtitle: widget.dashboardSubtitle ?? _defaultDashboardSubtitle(data.profile),
              badge: widget.dashboardBadge ?? l10n.roleLabel(data.profile.role),
              school: data.profile.schoolName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _AnimatedDashboardSection(
            delayIndex: 1,
            child: _TodayFocusCard(
              title: l10n.todayFocus,
              subtitle: data.profile.schoolName.isNotEmpty
                  ? l10n.realtimeDataFrom(data.profile.schoolName)
                  : l10n.realtimeDataFallback,
              statsCount: data.stats.length,
              quickActionsCount: widget.quickActions.length,
              icon: _primaryRoleIcon(widget.user.role),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _AnimatedDashboardSection(
            delayIndex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionTitle(
                  title: l10n.liveOverview,
                  subtitle: data.profile.schoolName.isNotEmpty
                      ? l10n.realtimeDataFrom(data.profile.schoolName)
                      : l10n.realtimeDataFallback,
                  icon: Icons.insights_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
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
              ],
            ),
          ),
          if (widget.quickActions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            _AnimatedDashboardSection(
              delayIndex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SectionTitle(
                    title: l10n.quickActions,
                    subtitle: l10n.defaultRoleSubtitle,
                    icon: Icons.flash_on_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 164,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.quickActions.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final action = widget.quickActions[index];
                        return SizedBox(
                          width: 220,
                          child: QuickActionCard(
                            icon: action.icon,
                            title: action.title,
                            subtitle: action.subtitle,
                            onTap: action.onTap,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (widget.supportsAgenda)
            ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              _AnimatedDashboardSection(
                delayIndex: 4,
                child: DashboardAgendaPreview(
                  token: widget.token,
                  title: widget.user.role.trim().toLowerCase() == 'parent'
                      ? l10n.upcomingFamilyAgenda
                      : l10n.upcomingAgenda,
                  emptyMessage: widget.agendaEmptyMessage ?? l10n.agendaEmptyTitle,
                  onOpenAgenda: () {
                    setState(() {
                      _currentIndex = 1;
                    });
                  },
                ),
              ),
            ],
          if (data.children.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(
              title: l10n.childrenSection,
              subtitle: l10n.childrenSectionSubtitle,
              icon: Icons.family_restroom_rounded,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...data.children.map(_buildChildCard),
          ],
          if (data.student != null) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(
              title: l10n.studentProfileSection,
              subtitle: l10n.studentProfileSubtitle,
              icon: Icons.school_rounded,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildChildCard(data.student!),
          ],
          if (data.sections.isNotEmpty) const SizedBox(height: AppSpacing.lg),
          ...data.sections.map(_buildDataSection),
          const SizedBox(height: AppSpacing.lg),
          _AnimatedDashboardSection(
            delayIndex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SectionTitle(
                  title: l10n.recentActivity,
                  subtitle: l10n.recentNotificationsSubtitle,
                  trailingText: l10n.openInbox,
                  icon: Icons.auto_graph_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (data.recentNotifications.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(l10n.noRecentNotifications),
                    ),
                  )
                else
                  ...data.recentNotifications.map(_buildNotificationCard),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildCard(DashboardChild child) {
    final l10n = AppLocalizations.of(context);
    final gradeText = child.averageGrade != null ? '${child.averageGrade}%' : l10n.noGradesYet;
    final attendanceText = child.attendanceStatus.isNotEmpty
        ? '${l10n.backendText(_headline(child.attendanceStatus))}${child.attendanceDate != null ? ' - ${child.attendanceDate}' : ''}'
        : l10n.noAttendanceRecorded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.surfaceMuted,
                    child: const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.name, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          child.classroom.isNotEmpty ? child.classroom : l10n.classroomNotAssigned,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _MetricPill(icon: Icons.fact_check_outlined, text: attendanceText)),
                  const SizedBox(width: 10),
                  Expanded(child: _MetricPill(icon: Icons.grade_outlined, text: gradeText)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(AppNotificationItem item) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          leading: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
                  Theme.of(context).colorScheme.secondary.withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              item.isRead ? Icons.mark_email_read_outlined : Icons.notifications_active_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          title: Text(l10n.backendText(item.title)),
          subtitle: Text(
            l10n.backendText(item.body),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildDataSection(DashboardSection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: AppLocalizations.of(context).dashboardSectionTitle(section.key, section.title),
            subtitle: AppLocalizations.of(context).dashboardSectionSubtitle(section.key, section.subtitle),
            icon: _iconForSectionKey(section.key),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (section.items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  AppLocalizations.of(context).dashboardSectionEmpty(section.key, section.emptyMessage),
                ),
              ),
            )
          else
            ...section.items.map(_buildSectionItemCard),
        ],
      ),
    );
  }

  Widget _buildSectionItemCard(DashboardSectionItem item) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            child: Icon(_iconForKey(item.iconKey), color: Theme.of(context).colorScheme.primary),
          ),
          title: Text(
            item.title.isNotEmpty ? l10n.backendText(item.title) : l10n.sectionItemFallback,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.trailing.isNotEmpty)
                Text(
                  l10n.backendText(item.trailing),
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
    );
  }

  Widget _buildAgendaUnavailable(AppLocalizations l10n) {
    return AppStateView(
      icon: Icons.calendar_month_outlined,
      title: l10n.agendaComingNext,
      message: l10n.agendaComingNextMessage,
    );
  }

  Widget _buildProfileTab(AppLocalizations l10n) {
    final data = _dashboardData;
    final profile = data?.profile;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        _initials(profile?.name.isNotEmpty == true ? profile!.name : widget.user.name),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.name.isNotEmpty == true ? profile!.name : widget.user.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.roleLabel(profile?.role ?? widget.user.role),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const MyEduLogo(compact: true),
                const SizedBox(height: 20),
                _ProfileRow(label: l10n.emailAddress, value: profile?.email ?? widget.user.email),
                if ((profile?.phone ?? '').isNotEmpty)
                  _ProfileRow(label: l10n.phone, value: profile!.phone),
                if ((profile?.schoolName ?? '').isNotEmpty)
                  _ProfileRow(label: l10n.school, value: profile!.schoolName),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.lock_reset_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(l10n.changePassword, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            l10n.changePasswordSubtitle,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: widget.token.isEmpty
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChangePasswordScreen(
                                  token: widget.token,
                                  authController: widget.authController,
                                ),
                              ),
                            );
                          },
                    child: Text(l10n.changePassword),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _defaultDashboardTitle(DashboardProfile profile) {
    final name = profile.name.isNotEmpty ? profile.name : widget.user.name;
    if (widget.user.role.trim().toLowerCase() == 'parent') {
      return AppLocalizations.of(context).familyOverviewFor(name);
    }
    if (widget.user.role.trim().toLowerCase() == 'student') {
      return AppLocalizations.of(context).readyForToday(name);
    }
    return AppLocalizations.of(context).welcomeBackName(name);
  }

  String _defaultDashboardSubtitle(DashboardProfile profile) {
    final l10n = AppLocalizations.of(context);
    if (widget.user.role.trim().toLowerCase() == 'parent') {
      return l10n.familyOverviewSubtitle;
    }
    if (widget.user.role.trim().toLowerCase() == 'student') {
      return l10n.studentOverviewSubtitle;
    }
    return l10n.defaultRoleSubtitle;
  }

  static String _headline(String value) {
    if (value.isEmpty) {
      return value;
    }

    return value[0].toUpperCase() + value.substring(1).toLowerCase();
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
      case 'apartment':
        return Icons.apartment_rounded;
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

  static IconData _iconForSectionKey(String key) {
    switch (key) {
      case 'attendance':
        return Icons.fact_check_outlined;
      case 'grades':
        return Icons.school_outlined;
      case 'finance':
        return Icons.payments_outlined;
      case 'messages':
        return Icons.forum_outlined;
      case 'alerts':
        return Icons.warning_amber_rounded;
      default:
        return Icons.widgets_outlined;
    }
  }

  Widget _notificationNavIcon(int unreadCount, {required bool selected}) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(selected ? Icons.notifications_active_rounded : Icons.notifications_none_rounded),
        if (unreadCount > 0)
          Positioned(
            right: -8,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(999),
              ),
              constraints: const BoxConstraints(minWidth: 18),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
      ],
    );
  }

  static IconData _primaryRoleIcon(String role) {
    switch (role.trim().toLowerCase()) {
      case 'parent':
        return Icons.family_restroom_rounded;
      case 'teacher':
        return Icons.cast_for_education_rounded;
      case 'admin':
        return Icons.dashboard_customize_rounded;
      case 'school_life':
        return Icons.qr_code_scanner_rounded;
      case 'student':
        return Icons.menu_book_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  static bool _supportsScanPermissionPrompt(String role) {
    switch (role.trim().toLowerCase()) {
      case 'teacher':
      case 'school_life':
        return true;
      default:
        return false;
    }
  }

  static bool _supportsMessagesForRole(String role) {
    switch (role.trim().toLowerCase()) {
      case 'admin':
      case 'director':
      case 'teacher':
      case 'parent':
        return true;
      default:
        return false;
    }
  }

  static bool _supportsHomeworkForRole(String role) {
    switch (role.trim().toLowerCase()) {
      case 'parent':
      case 'student':
      case 'teacher':
        return true;
      default:
        return false;
    }
  }
}

class _AnimatedDashboardSection extends StatelessWidget {
  const _AnimatedDashboardSection({
    required this.delayIndex,
    required this.child,
  });

  final int delayIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + (delayIndex * 70)),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? _) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 20),
          child: Opacity(
            opacity: value.clamp(0, 1),
            child: child,
          ),
        );
      },
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  const _TodayFocusCard({
    required this.title,
    required this.subtitle,
    required this.statsCount,
    required this.quickActionsCount,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final int statsCount;
  final int quickActionsCount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colorScheme.primary.withValues(alpha: 0.12),
            colorScheme.secondary.withValues(alpha: 0.08),
            colorScheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: colorScheme.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              _MiniStatPill(label: '$statsCount'),
              const SizedBox(height: 8),
              _MiniStatPill(label: '$quickActionsCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  const _MiniStatPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}

class _PermissionOnboardingSheet extends StatefulWidget {
  const _PermissionOnboardingSheet({
    required this.askNotifications,
    required this.askCamera,
    required this.onRequestNotifications,
    required this.onRequestCamera,
  });

  final bool askNotifications;
  final bool askCamera;
  final Future<void> Function() onRequestNotifications;
  final Future<void> Function() onRequestCamera;

  @override
  State<_PermissionOnboardingSheet> createState() => _PermissionOnboardingSheetState();
}

class _PermissionOnboardingSheetState extends State<_PermissionOnboardingSheet> {
  bool _notificationLoading = false;
  bool _cameraLoading = false;
  PermissionStatus? _notificationStatus;
  PermissionStatus? _cameraStatus;

  @override
  void initState() {
    super.initState();
    _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final notificationStatus = widget.askNotifications
        ? await AppPermissionService.notificationStatus()
        : null;
    final cameraStatus = widget.askCamera ? await AppPermissionService.cameraStatus() : null;

    if (!mounted) {
      return;
    }

    setState(() {
      _notificationStatus = notificationStatus;
      _cameraStatus = cameraStatus;
    });
  }

  Future<void> _runNotificationAction() async {
    setState(() {
      _notificationLoading = true;
    });
    await widget.onRequestNotifications();
    final notificationStatus = await AppPermissionService.notificationStatus();
    if (!mounted) {
      return;
    }
    setState(() {
      _notificationLoading = false;
      _notificationStatus = notificationStatus;
    });
  }

  Future<void> _runCameraAction() async {
    setState(() {
      _cameraLoading = true;
    });
    await widget.onRequestCamera();
    final cameraStatus = await AppPermissionService.cameraStatus();
    if (!mounted) {
      return;
    }
    setState(() {
      _cameraLoading = false;
      _cameraStatus = cameraStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.permissionCenterTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.permissionCenterSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              if (widget.askNotifications)
                _PermissionPromptTile(
                  icon: Icons.notifications_active_outlined,
                  title: l10n.permissionNotificationTitle,
                  subtitle: _permissionSubtitle(
                    l10n: l10n,
                    permission: _PermissionKind.notifications,
                    status: _notificationStatus,
                  ),
                  actionLabel: AppPermissionService.isPermanentlyDenied(_notificationStatus)
                      ? l10n.permissionOpenSettings
                      : l10n.permissionActivate,
                  statusLabel: _permissionStatusLabel(
                    l10n: l10n,
                    status: _notificationStatus,
                  ),
                  isGranted: AppPermissionService.isGranted(_notificationStatus),
                  isPermanentlyDenied:
                      AppPermissionService.isPermanentlyDenied(_notificationStatus),
                  isLoading: _notificationLoading,
                  onTap: AppPermissionService.isPermanentlyDenied(_notificationStatus)
                      ? () async {
                          await AppPermissionService.openSettings();
                        }
                      : _runNotificationAction,
                ),
              if (widget.askNotifications && widget.askCamera) const SizedBox(height: 12),
              if (widget.askCamera)
                _PermissionPromptTile(
                  icon: Icons.qr_code_scanner_rounded,
                  title: l10n.permissionCameraTitle,
                  subtitle: _permissionSubtitle(
                    l10n: l10n,
                    permission: _PermissionKind.camera,
                    status: _cameraStatus,
                  ),
                  actionLabel: AppPermissionService.isPermanentlyDenied(_cameraStatus)
                      ? l10n.permissionOpenSettings
                      : l10n.permissionActivate,
                  statusLabel: _permissionStatusLabel(
                    l10n: l10n,
                    status: _cameraStatus,
                  ),
                  isGranted: AppPermissionService.isGranted(_cameraStatus),
                  isPermanentlyDenied: AppPermissionService.isPermanentlyDenied(_cameraStatus),
                  isLoading: _cameraLoading,
                  onTap: AppPermissionService.isPermanentlyDenied(_cameraStatus)
                      ? () async {
                          await AppPermissionService.openSettings();
                        }
                      : _runCameraAction,
                ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.permissionMaybeLater),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _permissionSubtitle({
    required AppLocalizations l10n,
    required _PermissionKind permission,
    required PermissionStatus? status,
  }) {
    if (AppPermissionService.isGranted(status)) {
      return permission == _PermissionKind.notifications
          ? l10n.permissionNotificationsReady
          : l10n.permissionCameraReady;
    }

    if (AppPermissionService.isPermanentlyDenied(status)) {
      return permission == _PermissionKind.notifications
          ? l10n.permissionNotificationsPermanentlyDeniedHelp
          : l10n.permissionCameraPermanentlyDeniedHelp;
    }

    if (status == PermissionStatus.denied) {
      return permission == _PermissionKind.notifications
          ? l10n.permissionNotificationsDeniedHelp
          : l10n.permissionCameraDeniedHelp;
    }

    return permission == _PermissionKind.notifications
        ? l10n.permissionNotificationSubtitle
        : l10n.permissionCameraSubtitle;
  }

  String _permissionStatusLabel({
    required AppLocalizations l10n,
    required PermissionStatus? status,
  }) {
    if (AppPermissionService.isGranted(status)) {
      return l10n.permissionEnabledStatus;
    }
    if (AppPermissionService.isPermanentlyDenied(status)) {
      return l10n.permissionPermanentlyDeniedStatus;
    }
    if (status == PermissionStatus.denied) {
      return l10n.permissionDeniedStatus;
    }
    return l10n.permissionNeedsAttentionStatus;
  }
}

class _PermissionPromptTile extends StatelessWidget {
  const _PermissionPromptTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.statusLabel,
    required this.isGranted,
    required this.isPermanentlyDenied,
    required this.isLoading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final String statusLabel;
  final bool isGranted;
  final bool isPermanentlyDenied;
  final bool isLoading;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isGranted
                            ? colorScheme.primary.withValues(alpha: 0.12)
                            : isPermanentlyDenied
                                ? colorScheme.error.withValues(alpha: 0.12)
                                : colorScheme.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isGranted
                                  ? colorScheme.primary
                                  : isPermanentlyDenied
                                      ? colorScheme.error
                                      : colorScheme.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool compact = constraints.maxWidth < 340;
              final Widget button = SizedBox(
                width: compact ? double.infinity : null,
                child: FilledButton(
                  onPressed: isLoading || isGranted
                      ? null
                      : () {
                          onTap();
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : Text(isGranted ? AppLocalizations.of(context).permissionEnabledStatus : actionLabel),
                ),
              );

              if (compact) {
                return button;
              }

              return Row(
                children: <Widget>[
                  button,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

enum _PermissionKind { notifications, camera }

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(28),
      ),
    );
  }
}
