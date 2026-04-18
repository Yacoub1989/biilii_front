import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'Canal pour les notifications importantes',
    importance: Importance.max,
  );

  static Future<void> init() async {
    await _requestPermission();
    await _initLocalNotifications();
    await _setupFirebaseListeners();

    final token = await _messaging.getToken();
    print('🔥 FCM TOKEN = $token');

    if (token != null) {
      await sendTokenToBackend(token);
    }

    _messaging.onTokenRefresh.listen((newToken) async {
      print('🔥 NEW FCM TOKEN = $newToken');
      await sendTokenToBackend(newToken);
    });
  }

  static Future<void> _requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 Permission notification: ${settings.authorizationStatus}');
  }

  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        print('🖱 Notification cliquée, payload: ${response.payload}');
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  static Future<void> _setupFirebaseListeners() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print('📩 Notification reçue en foreground');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data: ${message.data}');

      await _showLocalNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🚀 Notification ouverte depuis background');
      print('Data: ${message.data}');
      _handleNotificationClick(message);
    });

    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      print('🚀 App ouverte depuis notification (app fermée)');
      _handleNotificationClick(initialMessage);
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'Canal pour les notifications importantes',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title ?? 'Notification',
      body: notification.body ?? '',
      notificationDetails: details,
      payload: jsonEncode(message.data),
    );
  }

  static void _handleNotificationClick(RemoteMessage message) {
    final data = message.data;

    print('👉 Navigation selon data: $data');

    // Exemple :
    // si tu envoies type=course ou screen=details
    // tu peux décider ici où naviguer
  }

  static Future<void> sendTokenToBackend(String token) async {
    final url = Uri.parse(
      'http://biiliiBackend.eba-phvqmhxm.eu-north-1.elasticbeanstalk.com/api/devices/register-token',
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );

      print('✅ Token envoyé au backend: ${response.statusCode}');
      print(response.body);
    } catch (e) {
      print('❌ Erreur envoi token backend: $e');
    }
  }
}