import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/agenda/parent_agenda_screen.dart';
import 'package:mobile/features/agenda/student_agenda_screen.dart';
import 'package:mobile/features/common/feature_placeholder_screen.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/notifications/notifications_screen.dart';
import 'package:mobile/models/app_user.dart';

enum AppFeature {
  agenda,
  notifications,
  attendance,
  finance,
  courses,
}

extension AppFeatureMeta on AppFeature {
  String title(AppLocalizations l10n) {
    switch (this) {
      case AppFeature.agenda:
        return l10n.agenda;
      case AppFeature.notifications:
        return l10n.notifications;
      case AppFeature.attendance:
        return l10n.attendance;
      case AppFeature.finance:
        return l10n.finance;
      case AppFeature.courses:
        return l10n.courses;
    }
  }

  String placeholderMessage(AppLocalizations l10n) {
    switch (this) {
      case AppFeature.agenda:
        return l10n.agendaComingNextMessage;
      case AppFeature.notifications:
        return l10n.notificationsEmptyMessage;
      case AppFeature.attendance:
        return l10n.agendaComingNextMessage;
      case AppFeature.finance:
        return l10n.agendaComingNextMessage;
      case AppFeature.courses:
        return l10n.agendaComingNextMessage;
    }
  }

  IconData get icon {
    switch (this) {
      case AppFeature.agenda:
        return Icons.calendar_month_rounded;
      case AppFeature.notifications:
        return Icons.notifications_active_outlined;
      case AppFeature.attendance:
        return Icons.fact_check_outlined;
      case AppFeature.finance:
        return Icons.account_balance_wallet_outlined;
      case AppFeature.courses:
        return Icons.menu_book_outlined;
    }
  }
}

class AppFeatureNavigation {
  static Future<void> open(
    BuildContext context,
    AppFeature feature, {
    AppUser? user,
    AuthController? authController,
    String? tokenOverride,
  }) {
    final l10n = AppLocalizations.of(context);
    if (feature == AppFeature.agenda) {
      final role = user?.role.trim().toLowerCase();
      final token = tokenOverride ?? authController?.token ?? '';

      if (role == 'parent' && token.isNotEmpty) {
        return Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ParentAgendaScreen(token: token),
          ),
        );
      }

      if (role == 'student' && token.isNotEmpty) {
        return Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StudentAgendaScreen(token: token),
          ),
        );
      }
    }

    if (feature == AppFeature.notifications) {
      final token = tokenOverride ?? authController?.token ?? '';
      if (token.isNotEmpty) {
        return Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => NotificationsScreen(token: token),
          ),
        );
      }
    }

    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FeaturePlaceholderScreen(
          title: feature.title(l10n),
          message: feature.placeholderMessage(l10n),
        ),
      ),
    );
  }
}
