import 'package:flutter/foundation.dart';
import 'package:mobile/core/controllers/app_settings_controller.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/auth_api_service.dart';
import 'package:mobile/services/auth_storage_service.dart';
import 'package:mobile/services/notification_service.dart';

enum AuthStatus { loading, authenticated, unauthenticated }

enum AuthRedirectScreen {
  admin,
  director,
  teacher,
  schoolLife,
  parent,
  student,
  fallback,
}

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthApiService authApiService,
    required AuthStorageService authStorageService,
  })  : _authApiService = authApiService,
        _authStorageService = authStorageService;

  final AuthApiService _authApiService;
  final AuthStorageService _authStorageService;

  AuthStatus _status = AuthStatus.loading;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _token;
  AppUser? _currentUser;

  AuthStatus get status => _status;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  AppUser? get currentUser => _currentUser;
  String? get token => _token;

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[AuthController] $message');
    }
  }

  String get _localizedSignInUnavailable =>
      AppLocalizations(AppSettingsController.instance.locale).signInUnavailable;

  AuthRedirectScreen getRedirectScreen(AppUser user) {
    switch (user.role.trim().toLowerCase()) {
      case 'super_admin':
      case 'admin':
        return AuthRedirectScreen.admin;
      case 'director':
        return AuthRedirectScreen.director;
      case 'teacher':
        return AuthRedirectScreen.teacher;
      case 'school_life':
        return AuthRedirectScreen.schoolLife;
      case 'parent':
        return AuthRedirectScreen.parent;
      case 'student':
        return AuthRedirectScreen.student;
      default:
        return AuthRedirectScreen.fallback;
    }
  }

  Future<void> bootstrap() async {
    _status = AuthStatus.loading;
    notifyListeners();

    final storedToken = await _authStorageService.readToken();
    _debugLog(
      'Bootstrap started. Stored token present: ${storedToken != null && storedToken.isNotEmpty}',
    );
    if (storedToken == null || storedToken.isEmpty) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      final user = await _authApiService.me(token: storedToken);
      _token = storedToken;
      _currentUser = user;
      _debugLog('Bootstrap /me succeeded for role: ${user.role}');
      _logRoleRouting(user);
      await _registerDeviceForPushSafely(authToken: storedToken, source: 'bootstrap');
      _status = AuthStatus.authenticated;
    } catch (error, stackTrace) {
      _debugLog('Bootstrap failed: $error');
      _debugLog('$stackTrace');
      await _authStorageService.clearToken();
      _token = null;
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _debugLog('Login started for email: ${email.trim()}');
      final result = await _authApiService.login(email: email, password: password);
      _debugLog('Login API call succeeded.');
      _debugLog('Token parsing succeeded: ${result.token.isNotEmpty}');
      _debugLog('Resolved login role: ${result.user.role}');
      _token = result.token;
      _currentUser = result.user;
      await _authStorageService.saveToken(result.token);
      _debugLog('Secure token storage succeeded.');
      _logRoleRouting(result.user);
      _status = AuthStatus.authenticated;
      await _registerDeviceForPushSafely(authToken: result.token, source: 'login');
      return true;
    } on ApiException catch (e) {
      _debugLog('Login API exception: ${e.statusCode} ${e.message}');
      _errorMessage = e.message;
      _status = AuthStatus.unauthenticated;
      return false;
    } catch (error, stackTrace) {
      _debugLog('Login unexpected failure: $error');
      _debugLog('$stackTrace');
      _errorMessage = _localizedSignInUnavailable;
      _status = AuthStatus.unauthenticated;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final activeToken = _token;
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (activeToken != null && activeToken.isNotEmpty) {
        await _authApiService.logout(token: activeToken);
      }
    } catch (_) {
      // Even if backend logout fails, local logout still proceeds.
    } finally {
      await _authStorageService.clearToken();
      _token = null;
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _logRoleRouting(AppUser user) {
    try {
      final target = getRedirectScreen(user);
      _debugLog('Role routing resolved: ${user.role} -> $target');
    } catch (error, stackTrace) {
      _debugLog('Role routing resolution threw: $error');
      _debugLog('$stackTrace');
    }
  }

  Future<void> _registerDeviceForPushSafely({
    required String authToken,
    required String source,
  }) async {
    try {
      await NotificationService.instance.registerDeviceForPush(authToken: authToken);
      _debugLog('Device push registration completed during $source.');
    } catch (error, stackTrace) {
      _debugLog('Device push registration failed during $source: $error');
      _debugLog('$stackTrace');
    }
  }
}
