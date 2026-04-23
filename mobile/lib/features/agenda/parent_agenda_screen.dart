import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/agenda/agenda_screen.dart';

class ParentAgendaScreen extends StatelessWidget {
  const ParentAgendaScreen({super.key, required this.token});

  final String token;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AgendaScreen(
      title: l10n.parentAgendaTitle,
      emptyMessage: l10n.parentAgendaEmpty,
      token: token,
    );
  }
}
