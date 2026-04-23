import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/controllers/app_settings_controller.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/navigation/app_notification_router.dart';
import 'package:mobile/core/navigation/app_role_router.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/auth/login_screen.dart';
import 'package:mobile/features/messages/message_unread_controller.dart';
import 'package:mobile/features/notifications/notification_unread_controller.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/auth_api_service.dart';
import 'package:mobile/services/auth_storage_service.dart';
import 'package:mobile/services/notification_service.dart';
import 'package:mobile/widgets/branding/myedu_logo.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _debugLog('App startup: bindings ready.');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  _debugLog('App startup: Firebase initialized.');

  await AppSettingsController.instance.load();
  _debugLog('App startup: settings loaded.');

  final apiClient = ApiClient();
  final authStorage = AuthStorageService();
  final authApi = AuthApiService(apiClient: apiClient);
  final authController = AuthController(
    authApiService: authApi,
    authStorageService: authStorage,
  );

  runApp(MyApp(authController: authController));
  unawaited(_initializeNotificationServices());
}

Future<void> _initializeNotificationServices() async {
  try {
    await NotificationService.instance.initialize();
    _debugLog('App startup: Notification services initialized.');
  } catch (error) {
    _debugLog('App startup: Notification initialization failed: $error');
  }
}

void _debugLog(String message) {
  if (kDebugMode) {
    debugPrint('[main] $message');
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.authController});

  final AuthController authController;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  String? _lastOpenedTargetKey;

  @override
  void initState() {
    super.initState();
    _debugLog('MyApp mounted. Starting auth bootstrap.');
    WidgetsBinding.instance.addObserver(this);
    widget.authController.addListener(_tryHandleOpenedNotificationTarget);
    widget.authController.addListener(_syncNotificationUnreadController);
    NotificationService.instance.openedMessage.addListener(_tryHandleOpenedNotificationTarget);
    NotificationService.instance.openedPayload.addListener(_tryHandleOpenedNotificationTarget);
    NotificationService.instance.unreadSignal.addListener(_handleIncomingNotificationSignal);
    _syncNotificationUnreadController();
    widget.authController.bootstrap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NotificationService.instance.unreadSignal.removeListener(_handleIncomingNotificationSignal);
    NotificationService.instance.openedPayload.removeListener(_tryHandleOpenedNotificationTarget);
    NotificationService.instance.openedMessage.removeListener(_tryHandleOpenedNotificationTarget);
    widget.authController.removeListener(_syncNotificationUnreadController);
    widget.authController.removeListener(_tryHandleOpenedNotificationTarget);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(NotificationUnreadController.instance.refresh(
        token: widget.authController.token,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsController.instance;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[widget.authController, settings]),
      builder: (BuildContext context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: _navigatorKey,
          onGenerateTitle: (BuildContext context) => AppLocalizations.of(context).appTitle,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: _buildHomeByStatus(widget.authController),
        );
      },
    );
  }

  Widget _buildHomeByStatus(AuthController controller) {
    switch (controller.status) {
      case AuthStatus.loading:
        return const _StartupLoadingScreen();
      case AuthStatus.authenticated:
        final user = controller.currentUser;
        if (user == null) {
          return const _StartupLoadingScreen();
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: KeyedSubtree(
            key: ValueKey<String>('dashboard-${user.role}-${user.id}'),
            child: AppRoleRouter.resolveDashboard(
              authController: controller,
              user: user,
            ),
          ),
        );
      case AuthStatus.unauthenticated:
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: LoginScreen(
            key: const ValueKey<String>('login-screen'),
            authController: controller,
          ),
        );
    }
  }

  void _tryHandleOpenedNotificationTarget() {
    final RemoteMessage? remoteMessage = NotificationService.instance.openedMessage.value;
    final Map<String, dynamic>? payloadData = NotificationService.instance.openedPayload.value;
    final token = widget.authController.token;
    final user = widget.authController.currentUser;

    if ((remoteMessage == null && payloadData == null) ||
        widget.authController.status != AuthStatus.authenticated ||
        token == null ||
        token.isEmpty ||
        user == null) {
      return;
    }

    final Map<String, dynamic>? data = payloadData ?? remoteMessage?.data;
    if (data == null || !AppNotificationRouter.canRoute(data)) {
      return;
    }

    final String? targetKey = AppNotificationRouter.targetKey(data);
    if (targetKey == null || targetKey == _lastOpenedTargetKey) {
      return;
    }

    final NavigatorState? navigator = _navigatorKey.currentState;
    if (navigator == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryHandleOpenedNotificationTarget());
      return;
    }

    final route = AppNotificationRouter.buildRoute(token: token, data: data);
    if (route == null) {
      return;
    }

    _lastOpenedTargetKey = targetKey;
    NotificationService.instance.openedMessage.value = null;
    NotificationService.instance.openedPayload.value = null;
    MessageUnreadController.instance.refresh(token: token);
    unawaited(navigator.push(route).then((_) {
      _lastOpenedTargetKey = null;
    }));
  }

  void _syncNotificationUnreadController() {
    if (widget.authController.status == AuthStatus.authenticated) {
      NotificationUnreadController.instance.bindToken(widget.authController.token);
      return;
    }

    NotificationUnreadController.instance.clear();
  }

  void _handleIncomingNotificationSignal() {
    NotificationUnreadController.instance.handleIncomingNotification();
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              colorScheme.surface,
              colorScheme.primary.withValues(alpha: 0.08),
              colorScheme.surface,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                        blurRadius: 28,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: const MyEduLogo(
                    size: 108,
                    showWordmark: false,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  AppLocalizations.of(context).brandTagline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
