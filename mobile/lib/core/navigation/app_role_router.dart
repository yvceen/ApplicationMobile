import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/admin/admin_dashboard_screen.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/director/director_dashboard_screen.dart';
import 'package:mobile/features/parent/parent_dashboard_screen.dart';
import 'package:mobile/features/school_life/school_life_dashboard_screen.dart';
import 'package:mobile/features/student/student_dashboard_screen.dart';
import 'package:mobile/features/teacher/teacher_dashboard_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class AppRoleRouter {
  static Widget resolveDashboard({
    required AuthController authController,
    required AppUser user,
  }) {
    final target = authController.getRedirectScreen(user);

    switch (target) {
      case AuthRedirectScreen.admin:
        return AdminDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.director:
        return DirectorDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.teacher:
        return TeacherDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.schoolLife:
        return SchoolLifeDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.parent:
        return ParentDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.student:
        return StudentDashboardScreen(authController: authController, user: user);
      case AuthRedirectScreen.fallback:
        return _UnknownRoleScreen(
          authController: authController,
          user: user,
        );
    }
  }
}

class _UnknownRoleScreen extends StatelessWidget {
  const _UnknownRoleScreen({
    required this.authController,
    required this.user,
  });

  final AuthController authController;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.roleAccessReview),
        actions: const <Widget>[AppShellActions()],
      ),
      body: Column(
        children: [
          Expanded(
            child: AppStateView(
              icon: Icons.admin_panel_settings_outlined,
              title: l10n.unsupportedMobileRole,
              message: l10n.unsupportedRoleMessage(user.role),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: authController.logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                ),
                child: Text(l10n.logout),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
