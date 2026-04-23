import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/widgets/app_shell_actions.dart';
import 'package:mobile/widgets/common/app_state_view.dart';

class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const <Widget>[AppShellActions()],
      ),
      body: AppStateView(
        icon: Icons.construction_rounded,
        title: l10n.featurePreparing(title),
        message: message,
      ),
    );
  }
}
