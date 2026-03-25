import 'dart:async';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/push_notif.dart';
import 'local_notification_service.dart';

class FcmService {
  FcmService({required FlutterLocalNotificationsPlugin localNotifications})
    : _localNotifications = localNotifications;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  final ValueNotifier<int> totalNotifications = ValueNotifier<int>(0);
  final ValueNotifier<String?> deviceToken = ValueNotifier<String?>(null);
  final StreamController<PushNotif> _notifController =
      StreamController<PushNotif>.broadcast();

  Stream<PushNotif> get notifications => _notifController.stream;

  Future<void> init() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    final token = await _messaging.getToken();
    deviceToken.value = token;
    if (kDebugMode && token != null && token.isNotEmpty) {
      log('FCM token received');
    }

    _onTokenRefreshSub?.cancel();
    _onTokenRefreshSub = _messaging.onTokenRefresh.listen((token) {
      deviceToken.value = token;
      if (kDebugMode) {
        log('FCM token refreshed');
      }
    });

    _onMessageSub?.cancel();
    _onMessageSub = FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );

    _onMessageOpenedSub?.cancel();
    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) {
      log('Notification clicked: ${message.messageId}');
      _emitNotification(message);
    });

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _emitNotification(initialMessage);
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          highImportanceChannelId,
          highImportanceChannelName,
          channelDescription: highImportanceChannelDescription,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );

    totalNotifications.value++;
    _emitNotification(message);
  }

  void _emitNotification(RemoteMessage message) {
    final notification = message.notification;
    final pushNotif = PushNotif(
      notification?.title ?? message.data['title']?.toString(),
      notification?.body ?? message.data['body']?.toString(),
    );
    _notifController.add(pushNotif);
  }

  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onMessageOpenedSub?.cancel();
    await _onTokenRefreshSub?.cancel();
    await _notifController.close();
    totalNotifications.dispose();
    deviceToken.dispose();
  }
}
