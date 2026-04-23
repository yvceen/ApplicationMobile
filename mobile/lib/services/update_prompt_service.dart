import 'package:mobile/models/app_update_info.dart';
import 'package:mobile/services/app_version_service.dart';

enum AppUpdateState { current, available, required }

class AppUpdateDecision {
  const AppUpdateDecision({
    required this.state,
    required this.installedVersion,
    required this.config,
  });

  final AppUpdateState state;
  final String installedVersion;
  final AppUpdateInfo config;

  bool get isRequired => state == AppUpdateState.required;
  bool get isAvailable => state == AppUpdateState.available;
}

class UpdatePromptService {
  UpdatePromptService({AppVersionService? appVersionService})
      : _appVersionService = appVersionService ?? const AppVersionService();

  static final Set<String> dismissedOptionalVersions = <String>{};

  final AppVersionService _appVersionService;

  Future<AppUpdateDecision?> evaluate(AppUpdateInfo? config) async {
    if (config == null || !config.hasData) {
      return null;
    }

    final installedVersion = await _appVersionService.currentVersion();
    final minimumVersion = config.minimumSupportedVersion.trim();
    if (minimumVersion.isNotEmpty &&
        _appVersionService.compareVersions(installedVersion, minimumVersion) < 0) {
      return AppUpdateDecision(
        state: AppUpdateState.required,
        installedVersion: installedVersion,
        config: config,
      );
    }

    final latestVersion = config.latestVersion.trim();
    if (latestVersion.isNotEmpty &&
        _appVersionService.compareVersions(installedVersion, latestVersion) < 0) {
      return AppUpdateDecision(
        state: AppUpdateState.available,
        installedVersion: installedVersion,
        config: config,
      );
    }

    return AppUpdateDecision(
      state: AppUpdateState.current,
      installedVersion: installedVersion,
      config: config,
    );
  }
}
