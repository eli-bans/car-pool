import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:carpooling_frontend/core/api/api_client.dart';
import 'package:carpooling_frontend/core/api/api_endpoints.dart';
import 'package:carpooling_frontend/core/storage/token_storage.dart';

// ─── Background message handler (top-level, outside any class) ──────────────

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is already initialized by the time this is called.
  // No UI actions here — just log or store locally if needed.
}

// ─── FcmService ──────────────────────────────────────────────────────────────

/// Manages the full FCM lifecycle:
///   1. Request permission
///   2. Fetch and register the device token with the backend
///   3. Display foreground notifications (Android requires local notifications)
///   4. Handle notification taps to navigate the user
///   5. Refresh the token when FCM rotates it
class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final _messaging = FirebaseMessaging.instance;

  /// Android high-priority notification channel (required for heads-up display).
  static const _androidChannel = AndroidNotificationChannel(
    'lume_high_importance',
    'Lume Notifications',
    description: 'Ride bookings, payments and trip updates.',
    importance: Importance.high,
    playSound: true,
  );

  final _localNotifications = FlutterLocalNotificationsPlugin();

  /// Navigation key — set by main.dart so we can navigate from handlers.
  static GlobalKey<NavigatorState>? navigatorKey;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Call once after Firebase.initializeApp() and after the user is logged in.
  Future<void> initialize() async {
    await _requestPermission();
    await _setupLocalNotifications();
    _setupForegroundHandler();
    _setupNotificationTapHandler();
    await _registerToken();
    _setupTokenRefresh();

    // Register the background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  /// Deregister the current token when the user logs out.
  Future<void> deregisterToken() async {
    final token = await _messaging.getToken();
    if (token == null) return;
    final isDemo = await TokenStorage.instance.isDemoMode();
    if (isDemo) return;
    try {
      await ApiClient.instance.delete(ApiEndpoints.deviceTokens);
    } catch (_) {}
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint(
        '[FCM] Permission: ${settings.authorizationStatus.name}');
  }

  Future<void> _setupLocalNotifications() async {
    // Create the Android notification channel
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_androidChannel);

    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (details) {
        _handleNotificationPayload(details.payload);
      },
    );
  }

  void _setupForegroundHandler() {
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;

      // On iOS, Firebase shows the banner automatically in foreground.
      // On Android, we must show it ourselves via local notifications.
      if (Platform.isAndroid) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _androidChannel.id,
              _androidChannel.name,
              channelDescription: _androidChannel.description,
              icon: '@mipmap/ic_launcher',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          payload: _buildPayload(message.data),
        );
      }
    });
  }

  void _setupNotificationTapHandler() {
    // App was in background — user tapped the notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNotificationPayload(_buildPayload(message.data));
    });

    // App was terminated — user tapped the notification to open it
    _messaging.getInitialMessage().then((message) {
      if (message != null) {
        _handleNotificationPayload(_buildPayload(message.data));
      }
    });
  }

  /// Navigate to the right screen based on the notification data payload.
  void _handleNotificationPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final nav = navigatorKey?.currentState;
    if (nav == null) return;

    // Payload format: "booking_id=<id>" or "trip_id=<id>" etc.
    // Route booking-related taps → My Trips screen (bookings tab).
    if (payload.contains('booking_id') || payload.contains('trip_id')) {
      nav.pushNamedAndRemoveUntil('/bookings', (route) => route.isFirst);
    }
  }

  String _buildPayload(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join('&');
  }

  Future<void> _registerToken() async {
    final isDemo = await TokenStorage.instance.isDemoMode();
    if (isDemo) return;

    final token = await _messaging.getToken();
    if (token == null) return;

    await _sendTokenToBackend(token);
  }

  void _setupTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final isDemo = await TokenStorage.instance.isDemoMode();
      if (isDemo) return;
      await _sendTokenToBackend(newToken);
    });
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final platform = Platform.isIOS ? 'ios' : 'android';
      await ApiClient.instance.post(
        ApiEndpoints.deviceTokens,
        data: {'token': token, 'platform': platform},
      );
      debugPrint('[FCM] Token registered with backend.');
    } catch (e) {
      debugPrint('[FCM] Failed to register token: $e');
    }
  }
}
