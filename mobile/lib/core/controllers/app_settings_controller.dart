import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mobile/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsController extends ChangeNotifier {
  AppSettingsController._();

  static final AppSettingsController instance = AppSettingsController._();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
    Locale('en'),
  ];

  late SharedPreferences _prefs;
  Locale _locale = const Locale('fr');
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  bool _notificationPromptSeen = false;
  bool _cameraPromptSeen = false;
  bool _isLoaded = false;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get notificationPromptSeen => _notificationPromptSeen;
  bool get cameraPromptSeen => _cameraPromptSeen;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    final savedLocale = _prefs.getString(StorageKeys.appLocale);
    final savedThemeMode = _prefs.getString(StorageKeys.appThemeMode);
    final savedNotifications = _prefs.getBool(StorageKeys.notificationsEnabled);
    final notificationPromptSeen = _prefs.getBool(StorageKeys.notificationPromptSeen);
    final cameraPromptSeen = _prefs.getBool(StorageKeys.cameraPromptSeen);

    _locale = _resolveLocale(savedLocale);
    _themeMode = _resolveThemeMode(savedThemeMode);
    _notificationsEnabled = savedNotifications ?? true;
    _notificationPromptSeen = notificationPromptSeen ?? false;
    _cameraPromptSeen = cameraPromptSeen ?? false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) {
      return;
    }

    _locale = locale;
    await _prefs.setString(StorageKeys.appLocale, locale.languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    if (_themeMode == themeMode) {
      return;
    }

    _themeMode = themeMode;
    await _prefs.setString(StorageKeys.appThemeMode, themeMode.name);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) {
      return;
    }

    _notificationsEnabled = enabled;
    await _prefs.setBool(StorageKeys.notificationsEnabled, enabled);
    notifyListeners();
  }

  Future<void> markNotificationPromptSeen() async {
    if (_notificationPromptSeen) {
      return;
    }

    _notificationPromptSeen = true;
    await _prefs.setBool(StorageKeys.notificationPromptSeen, true);
    notifyListeners();
  }

  Future<void> markCameraPromptSeen() async {
    if (_cameraPromptSeen) {
      return;
    }

    _cameraPromptSeen = true;
    await _prefs.setBool(StorageKeys.cameraPromptSeen, true);
    notifyListeners();
  }

  Locale _resolveLocale(String? savedLocale) {
    if (savedLocale != null) {
      return _findSupportedLocale(savedLocale);
    }

    final deviceLocale = PlatformDispatcher.instance.locale.languageCode;
    if (supportedLocales.any((Locale locale) => locale.languageCode == deviceLocale)) {
      return Locale(deviceLocale);
    }

    return const Locale('fr');
  }

  ThemeMode _resolveThemeMode(String? savedThemeMode) {
    return ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == savedThemeMode,
      orElse: () => ThemeMode.system,
    );
  }

  Locale _findSupportedLocale(String languageCode) {
    return supportedLocales.firstWhere(
      (Locale locale) => locale.languageCode == languageCode,
      orElse: () => const Locale('fr'),
    );
  }
}
