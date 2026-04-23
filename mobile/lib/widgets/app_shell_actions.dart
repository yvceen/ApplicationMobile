import 'package:flutter/material.dart';
import 'package:mobile/core/controllers/app_settings_controller.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/features/settings/settings_screen.dart';

class AppShellActions extends StatelessWidget {
  const AppShellActions({
    super.key,
    this.showSettings = true,
  });

  final bool showSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsController.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopupMenuButton<Locale>(
              tooltip: l10n.language,
              icon: const Icon(Icons.language_rounded),
              initialValue: settings.locale,
              onSelected: settings.setLocale,
              itemBuilder: (BuildContext context) {
                return AppSettingsController.supportedLocales
                    .map(
                      (Locale locale) => PopupMenuItem<Locale>(
                        value: locale,
                        child: Row(
                          children: [
                            if (settings.locale.languageCode == locale.languageCode)
                              const Icon(Icons.check_rounded, size: 18)
                            else
                              const SizedBox(width: 18),
                            const SizedBox(width: 10),
                            Text(l10n.languageLabel(locale.languageCode)),
                          ],
                        ),
                      ),
                    )
                    .toList();
              },
            ),
            PopupMenuButton<ThemeMode>(
              tooltip: l10n.theme,
              icon: Icon(_themeIcon(settings.themeMode)),
              initialValue: settings.themeMode,
              onSelected: settings.setThemeMode,
              itemBuilder: (BuildContext context) {
                return ThemeMode.values
                    .map(
                      (ThemeMode mode) => PopupMenuItem<ThemeMode>(
                        value: mode,
                        child: Row(
                          children: [
                            if (settings.themeMode == mode)
                              const Icon(Icons.check_rounded, size: 18)
                            else
                              const SizedBox(width: 18),
                            const SizedBox(width: 10),
                            Text(l10n.themeLabel(mode)),
                          ],
                        ),
                      ),
                    )
                    .toList();
              },
            ),
            if (showSettings)
              IconButton(
                tooltip: l10n.settings,
                icon: const Icon(Icons.tune_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  static IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }
}
