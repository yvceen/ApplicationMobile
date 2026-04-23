import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/agenda/agenda_screen.dart';

class StudentAgendaScreen extends StatelessWidget {
  const StudentAgendaScreen({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AgendaScreen(
      title: l10n.studentAgendaTitle,
      emptyMessage: l10n.studentAgendaEmpty,
      token: token,
    );
  }
}
