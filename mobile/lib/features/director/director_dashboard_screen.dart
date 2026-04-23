import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/common/role_insights_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/role_dashboard_scaffold.dart';

class DirectorDashboardScreen extends StatelessWidget {
  const DirectorDashboardScreen({
    super.key,
    required this.authController,
    required this.user,
  });

  final AuthController authController;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return RoleDashboardScaffold(
      title: l10n.directorDashboard,
      roleName: l10n.roleLabel(user.role),
      user: user,
      token: authController.token ?? '',
      authController: authController,
      isLoggingOut: authController.isSubmitting,
      onLogout: authController.logout,
      dashboardTitle: l10n.directorWorkspaceTitle,
      dashboardSubtitle: l10n.directorWorkspaceSubtitle,
      dashboardBadge: l10n.directorSpace,
      quickActions: (authController.token ?? '').isEmpty
          ? const <DashboardQuickAction>[]
          : <DashboardQuickAction>[
              DashboardQuickAction(
                icon: Icons.insights_outlined,
                title: l10n.roleInsightsTitle(user.role),
                subtitle: l10n.roleInsightsSubtitle(user.role),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoleInsightsScreen(
                        token: authController.token ?? '',
                        role: user.role,
                        sectionKeys: const <String>[
                          'attendance',
                          'classrooms_no_courses',
                          'teachers_no_homeworks',
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }
}
