import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/common/role_insights_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/role_dashboard_scaffold.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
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
      title: user.role == 'super_admin' ? l10n.roleInsightsTitle(user.role) : l10n.adminDashboard,
      roleName: l10n.roleLabel(user.role),
      user: user,
      token: authController.token ?? '',
      authController: authController,
      isLoggingOut: authController.isSubmitting,
      onLogout: authController.logout,
      dashboardTitle: user.role == 'super_admin' ? l10n.roleInsightsTitle(user.role) : l10n.adminWorkspaceTitle,
      dashboardSubtitle: user.role == 'super_admin' ? l10n.roleInsightsSubtitle(user.role) : l10n.adminWorkspaceSubtitle,
      dashboardBadge: user.role == 'super_admin' ? l10n.globalAdmin : l10n.adminSpace,
      quickActions: (authController.token ?? '').isEmpty
          ? const <DashboardQuickAction>[]
          : <DashboardQuickAction>[
              DashboardQuickAction(
                icon: user.role == 'super_admin'
                    ? Icons.domain_outlined
                    : Icons.admin_panel_settings_outlined,
                title: l10n.roleInsightsTitle(user.role),
                subtitle: l10n.roleInsightsSubtitle(user.role),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoleInsightsScreen(
                        token: authController.token ?? '',
                        role: user.role,
                        sectionKeys: user.role == 'super_admin'
                            ? const <String>['global_status', 'schools']
                            : const <String>['pending_homeworks', 'recent_payments'],
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }
}
