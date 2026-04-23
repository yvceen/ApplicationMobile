import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/common/role_insights_screen.dart';
import 'package:mobile/features/documents/documents_screen.dart';
import 'package:mobile/features/homework/homework_list_screen.dart';
import 'package:mobile/features/school_life/behavior_notes_screen.dart';
import 'package:mobile/features/transport/transport_screen.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/widgets/role_dashboard_scaffold.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({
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
      title: l10n.studentDashboard,
      roleName: l10n.roleLabel(user.role),
      user: user,
      token: authController.token ?? '',
      authController: authController,
      isLoggingOut: authController.isSubmitting,
      onLogout: authController.logout,
      dashboardTitle: l10n.readyForToday(user.name.isNotEmpty ? user.name : l10n.studentDashboard),
      dashboardSubtitle: l10n.studentOverviewSubtitle,
      dashboardBadge: l10n.studentSpace,
      supportsAgenda: true,
      agendaTitle: l10n.studentAgendaTitle,
      agendaEmptyMessage: l10n.studentAgendaEmpty,
      quickActions: (authController.token ?? '').isEmpty
          ? const <DashboardQuickAction>[]
          : <DashboardQuickAction>[
              DashboardQuickAction(
                icon: Icons.school_outlined,
                title: l10n.roleInsightsTitle(user.role),
                subtitle: l10n.roleInsightsSubtitle(user.role),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoleInsightsScreen(
                        token: authController.token ?? '',
                        role: user.role,
                        sectionKeys: const <String>[
                          'subject_averages',
                          'attendance_history',
                          'upcoming_homeworks',
                        ],
                        includeStudent: true,
                      ),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.directions_bus_filled_outlined,
                title: l10n.transportTitle,
                subtitle: l10n.transportSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TransportScreen(
                        token: authController.token ?? '',
                      ),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.folder_copy_outlined,
                title: l10n.documentsTitle,
                subtitle: l10n.documentsSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DocumentsScreen(
                        token: authController.token ?? '',
                      ),
                    ),
                  );
                },
              ),
              DashboardQuickAction(
                icon: Icons.description_outlined,
                title: l10n.behaviorNotesTitle,
                subtitle: l10n.behaviorNotesSubtitle,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BehaviorNotesScreen(
                        token: authController.token ?? '',
                      ),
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
                        token: authController.token ?? '',
                      ),
                    ),
                  );
                },
              ),
            ],
    );
  }
}
