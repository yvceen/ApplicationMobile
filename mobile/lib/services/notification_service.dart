import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mobile/firebase_options.dart';
import 'package:mobile/services/api_client.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  await NotificationService.instance.initialize();
  NotificationService.instance.logIncomingMessage('background', message);

  if (message.notification != null) {
    return;
  }

  await NotificationService.instance.showForegroundNotification(
    title: NotificationService.notificationTitle(message),
    body: NotificationService.notificationBody(message),
    payload: jsonEncode(message.data),
  );
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'myedu_general',
    'MyEdu Notifications',
    description: 'General alerts and updates for MyEdu users.',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final ApiClient _apiClient = ApiClient();
  final ValueNotifier<RemoteMessage?> openedMessage = ValueNotifier<RemoteMessage?>(null);
  final ValueNotifier<Map<String, dynamic>?> openedPayload = ValueNotifier<Map<String, dynamic>?>(null);
  final ValueNotifier<int> unreadSignal = ValueNotifier<int>(0);

  bool _initialized = false;
  Future<void>? _initializeFuture;
  bool _firebaseReady = false;
  String? _currentRegisteredToken;
  String? _activeAuthToken;
  bool _tokenRefreshListenerAttached = false;

  bool get isRemotePushConfigured => _firebaseReady;

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[NotificationService] $message');
    }
  }

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    if (_initializeFuture != null) {
      return _initializeFuture!;
    }

    _initializeFuture = _initializeInternal();
    try {
      await _initializeFuture!;
    } finally {
      _initializeFuture = null;
    }
  }

  Future<void> _initializeInternal() async {
    if (_initialized) {
      return;
    }

    _debugLog('Initializing notification services.');

    const androidSettings = AndroidInitializationSettings('@drawable/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: backgroundNotificationTap,
      onDidReceiveBackgroundNotificationResponse: backgroundNotificationTap,
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_channel);

    _firebaseReady = await _tryInitializeFirebase();
    _initialized = true;

    _debugLog('Notification initialization completed. Firebase ready: $_firebaseReady');
  }

  Future<bool> _tryInitializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        _debugLog('Firebase.initializeApp() succeeded.');
      } else {
        _debugLog('Firebase already initialized.');
      }

      await FirebaseMessaging.instance.setAutoInitEnabled(true);

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        logIncomingMessage('foreground', message);
        await showForegroundNotification(
          title: notificationTitle(message),
          body: notificationBody(message),
          payload: jsonEncode(message.data),
        );
        _notifyUnreadSignal();
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _debugLog('Push notification opened app: ${message.messageId}');
        openedMessage.value = message;
        _notifyUnreadSignal();
      });

      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _debugLog('App launched from notification: ${initialMessage.messageId}');
        openedMessage.value = initialMessage;
        _notifyUnreadSignal();
      }

      return true;
    } catch (error) {
      _debugLog('Firebase Messaging unavailable: $error');
      return false;
    }
  }

  Future<bool> requestPermission() async {
    await initialize();

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final darwinPlugin =
        _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final macPlugin =
        _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();

    bool? granted;

    if (androidPlugin != null) {
      granted = await androidPlugin.requestNotificationsPermission();
    }

    granted ??=
        await darwinPlugin?.requestPermissions(alert: true, badge: true, sound: true);

    granted ??=
        await macPlugin?.requestPermissions(alert: true, badge: true, sound: true);

    if (_firebaseReady) {
      final firebaseSettings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      granted = granted ??
          (firebaseSettings.authorizationStatus == AuthorizationStatus.authorized ||
              firebaseSettings.authorizationStatus == AuthorizationStatus.provisional);

      _debugLog('Firebase notification authorization: ${firebaseSettings.authorizationStatus}');
    }

    _debugLog('Local notification permission granted: ${granted ?? true}');
    return granted ?? true;
  }

  Future<void> showTestNotification({
    required String title,
    required String body,
  }) async {
    await initialize();
    await showForegroundNotification(title: title, body: body);
  }

  Future<void> showForegroundNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'myedu_general',
      'MyEdu Notifications',
      channelDescription: 'General alerts and updates for MyEdu users.',
      importance: Importance.max,
      priority: Priority.high,
    );

    const darwinDetails = DarwinNotificationDetails();

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      ),
      payload: payload,
    );
  }

  Future<void> registerDeviceForPush({
    required String authToken,
  }) async {
    await initialize();

    _activeAuthToken = authToken;

    if (!_firebaseReady || authToken.isEmpty) {
      _debugLog(
        'Skipping device registration. Firebase ready: $_firebaseReady, auth token present: ${authToken.isNotEmpty}',
      );
      return;
    }

    _debugLog('Registering device for push notifications.');

    final fcmToken = await getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty || fcmToken == _currentRegisteredToken) {
      _debugLog('Skipping device registration because no new FCM token is available.');
      return;
    }

    final response = await _apiClient.post(
      '/mobile/device-tokens',
      token: authToken,
      body: <String, dynamic>{
        'token': fcmToken,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      },
    );

    _debugLog('Device token registration response: $response');

    _currentRegisteredToken = fcmToken;
    _debugLog('Device push token registered successfully.');

    _bindTokenRefreshListenerIfNeeded();
  }

  Future<String?> getFcmToken() async {
    if (!_firebaseReady) {
      _debugLog('FCM token requested before Firebase was ready.');
      return null;
    }

    try {
      final token = await FirebaseMessaging.instance.getToken();
      _debugLog('FCM token: $token');
      return token;
    } catch (error) {
      _debugLog('Failed to retrieve FCM token: $error');
      return null;
    }
  }

  void logIncomingMessage(String source, RemoteMessage message) {
    _debugLog(
      'Incoming $source notification: '
      'id=${message.messageId}, '
      'title=${notificationTitle(message)}, '
      'body=${notificationBody(message)}, '
      'data=${message.data}',
    );
  }

  static String notificationTitle(RemoteMessage message) {
    return message.notification?.title ??
        (message.data['title'] as String?) ??
        'MyEdu';
  }

  static String notificationBody(RemoteMessage message) {
    return message.notification?.body ??
        (message.data['body'] as String?) ??
        'You have a new notification.';
  }

  void _bindTokenRefreshListenerIfNeeded() {
    if (_tokenRefreshListenerAttached) {
      return;
    }

    _tokenRefreshListenerAttached = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((String refreshedToken) async {
      _debugLog('FCM token refresh received: $refreshedToken');
      _currentRegisteredToken = refreshedToken;

      final authToken = _activeAuthToken;
      if (authToken == null || authToken.isEmpty) {
        _debugLog('Skipping refreshed token registration because auth token is unavailable.');
        return;
      }

      try {
        final response = await _apiClient.post(
          '/mobile/device-tokens',
          token: authToken,
          body: <String, dynamic>{
            'token': refreshedToken,
            'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
          },
        );

        _debugLog('Refreshed device token registration response: $response');
        _debugLog('Refreshed device push token registered successfully.');
      } catch (error) {
        _debugLog('Failed to register refreshed push token: $error');
      }
    });
  }

  void _notifyUnreadSignal() {
    unreadSignal.value = unreadSignal.value + 1;
  }

  @pragma('vm:entry-point')
  static Future<void> backgroundNotificationTap(NotificationResponse response) async {
    NotificationService.instance.handleNotificationPayload(response.payload);
  }

  void handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      if (kDebugMode) {
        debugPrint('Notification tapped without payload.');
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('Notification tapped with payload: $payload');
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        openedPayload.value = decoded;
      }
    } catch (error) {
      _debugLog('Unable to parse notification payload: $error');
    }
  }
}
