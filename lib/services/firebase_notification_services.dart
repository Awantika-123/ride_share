import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/features/auth/data/repo/auth_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/services/session_service.dart';

const String kNotificationChannelId = 'high_importance_channel';
const String kNotificationChannelName = 'Ride Updates & Messages';
const String kNotificationChannelDesc =
    'Notifications for booking requests, ride updates, and chat messages.';

const AndroidNotificationChannel _androidChannel = AndroidNotificationChannel(
  kNotificationChannelId,
  kNotificationChannelName,
  description: kNotificationChannelDesc,
  importance: Importance.high,
);

/// Top-level handler for background/terminated FCM messages.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    printMessage('📩 FCM background message: ${message.messageId}');
  } catch (e) {
    printMessage('⚠️ FCM background init error: $e');
  }
}

class FirebaseNotificationServices extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final RxString fcmToken = ''.obs;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  bool _initialized = false;

  Future<FirebaseNotificationServices> init() async {
    if (_initialized) return this;
    _initialized = true;

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _requestPermissions();
      await _initLocalNotifications();

      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      await _refreshToken();

      // ignore: deprecated_member_use
      _onTokenRefreshSub = _messaging.onTokenRefresh.listen((newToken) {
        fcmToken.value = newToken;
        printMessage('🔁 FCM token refreshed');
        syncFcmToken(token: newToken);
      });

      _onMessageSub = FirebaseMessaging.onMessage.listen(_handleForeground);
      _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        (msg) => _handleNotificationNavigation(msg.data),
      );

      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        Future.delayed(
          const Duration(milliseconds: 500),
          () => _handleNotificationNavigation(initialMessage.data),
        );
      }
    } catch (e) {
      printMessage('⚠️ FirebaseNotificationServices init error: $e');
    }

    return this;
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    printMessage('🔔 Notification permission: ${settings.authorizationStatus}');

    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map) {
            _handleNotificationNavigation(Map<String, dynamic>.from(decoded));
          }
        } catch (e) {
          printMessage('⚠️ Notification payload decode error: $e');
        }
      },
    );

    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_androidChannel);
    }
  }

  Future<String?> _refreshToken() async {
    try {
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        fcmToken.value = token;
        printMessage('📱 FCM token acquired');
        await syncFcmToken(token: token);
      }
      return token;
    } catch (e) {
      printMessage('⚠️ Could not get FCM token: $e');
      return null;
    }
  }

  Future<void> _handleForeground(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();

    if (Get.isRegistered<UserProfileState>()) {
      UserProfileState.to.unreadNotifications.value++;
    }

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    await _localNotifications.show(
      id: message.hashCode,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          kNotificationChannelId,
          kNotificationChannelName,
          channelDescription: kNotificationChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    if (!Get.isRegistered<SessionService>() ||
        !Get.find<SessionService>().isLoggedIn) {
      return;
    }

    final type = (data['type'] ?? '').toString().toLowerCase();
    final rawRideId = data['ride_id'];
    final rideId = rawRideId is int
        ? rawRideId
        : int.tryParse(rawRideId?.toString() ?? '');

    if (rideId != null && rideId > 0) {
      if (type.contains('request') || type.contains('driver')) {
        Get.toNamed(AppRoutes.publishRideDetails, arguments: rideId);
        return;
      }
      if (type.contains('booking')) {
        Get.toNamed(AppRoutes.bookedRideDetails, arguments: rideId);
        return;
      }
      Get.toNamed(AppRoutes.rideDetails, arguments: rideId);
      return;
    }

    if (type.contains('chat') || type.contains('message')) {
      Get.toNamed(AppRoutes.chatList);
      return;
    }

    Get.toNamed(AppRoutes.notifications);
  }

  /// Registers the current device FCM token with `POST /auth/fcm-token`.
  Future<bool> syncFcmToken({String? token, String? deviceType}) async {
    if (!Get.isRegistered<SessionService>() ||
        !Get.find<SessionService>().isLoggedIn) {
      return false;
    }

    final resolved = (token ?? fcmToken.value).trim();
    if (resolved.isEmpty) {
      try {
        // ignore: deprecated_member_use
        final fetched = await _messaging.getToken();
        if (fetched == null || fetched.isEmpty) return false;
        fcmToken.value = fetched;
        return await syncFcmToken(token: fetched, deviceType: deviceType);
      } catch (e) {
        printMessage('⚠️ Unable to fetch FCM token for sync: $e');
        return false;
      }
    }

    try {
      final authRepo = Get.isRegistered<AuthRepo>()
          ? Get.find<AuthRepo>()
          : AuthRepoImpl();
      await authRepo.registerFcmToken(
        token: resolved,
        deviceType: deviceType,
      );
      return true;
    } on Exception catch (e) {
      printMessage('⚠️ Failed to register FCM token: $e');
      return false;
    }
  }

  @override
  void onClose() {
    _onMessageSub?.cancel();
    _onMessageOpenedSub?.cancel();
    _onTokenRefreshSub?.cancel();
    super.onClose();
  }
}
