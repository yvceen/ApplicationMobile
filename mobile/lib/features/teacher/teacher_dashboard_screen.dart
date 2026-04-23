import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/common/role_insights_screen.dart';
import 'package:mobile/features/homework/homework_list_screen.dart';
import 'package:mobile/features/school_life/attendance_scan_screen.dart';
import 'package:mobile/features/teacher/teacher_attendance_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/role_dashboard_scaffold.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.authController,
    required this.user,
  });

  final AuthController authController;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final token = authController.token ?? '';

    return RoleDashboardScaffold(
      title: l10n.teacherDashboard,
      roleName: l10n.roleLabel(user.role),
      user: user,
      token: token,
      authController: authController,
      isLoggingOut: authController.isSubmitting,
      onLogout: authController.logout,
      dashboardTitle: l10n.teacherWorkspaceTitle,
      dashboardSubtitle: l10n.teacherWorkspaceSubtitle,
      dashboardBadge: l10n.teacherSpace,
      quickActions: token.isEmpty
          ? const <DashboardQuickAction>[]
          : <DashboardQuickAction>[
              DashboardQuickAction(
                icon: Icons.class_outlined,
                title: l10n.roleInsightsTitle(user.role),
                subtitle: l10n.roleInsightsSubtitle(user.role),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoleInsightsScreen(
                        token: token,
                        role: user.role,
                        sectionKeys: const <String>[
                          'assigned_classes',
                          'attendance_pending',
                          'recent_sessions',
                          'timetable',
                        ],
                      ),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.fact_check_outlined,
                title: 'Manual attendance',
                subtitle: 'Open the live classroom register and update it later if needed.',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TeacherAttendanceScreen(token: token),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.assignment_outlined,
                title: l10n.homeworkHistoryTitle,
                subtitle: l10n.homeworkHistorySubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HomeworkListScreen(
                        token: token,
                        allowTeacherCreate: true,
                      ),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.qr_code_scanner_rounded,
                title: l10n.scanAttendance,
                subtitle: l10n.teacherToolsSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AttendanceScanScreen(
                        token: token,
                        title: l10n.scanAttendance,
                        subtitle: l10n.teacherToolsSubtitle,
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }
}
