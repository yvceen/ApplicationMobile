import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/school_life/attendance_scan_screen.dart';
import 'package:mobile/features/school_life/school_life_operations_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/role_dashboard_scaffold.dart';

class SchoolLifeDashboardScreen extends StatelessWidget {
  const SchoolLifeDashboardScreen({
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
      title: l10n.schoolLifeDashboard,
      roleName: l10n.roleLabel(user.role),
      user: user,
      token: token,
      authController: authController,
      isLoggingOut: authController.isSubmitting,
      onLogout: authController.logout,
      dashboardTitle: l10n.schoolLifeWorkspaceTitle,
      dashboardSubtitle: l10n.schoolLifeWorkspaceSubtitle,
      dashboardBadge: l10n.schoolLifeSpace,
      quickActions: token.isEmpty
          ? const <DashboardQuickAction>[]
          : <DashboardQuickAction>[
              DashboardQuickAction(
                icon: Icons.manage_search_rounded,
                title: l10n.schoolLifeOperations,
                subtitle: l10n.schoolLifeOperationsSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SchoolLifeOperationsScreen(token: token),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.qr_code_scanner_rounded,
                title: l10n.scanAttendance,
                subtitle: l10n.scanAttendanceSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AttendanceScanScreen(
                        token: token,
                        title: l10n.scanAttendance,
                        subtitle: l10n.scanAttendanceSubtitle,
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }
}
