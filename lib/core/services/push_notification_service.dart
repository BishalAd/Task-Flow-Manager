import 'package:firebase_messaging/firebase_messaging.dart';

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    await _requestPermissions();
    await _getToken();
    _setupForegroundMessageHandler();
    _setupBackgroundMessageHandler();
    _setupOnMessageOpenedApp();
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  Future<void> _getToken() async {
    try {
      final token = await _messaging.getToken();
      print('FCM Token: $token');
      // Send token to your server here
    } catch (e) {
      print('Error getting FCM token: $e');
    }
  }

  void _setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.notification?.title}');
      // Handle foreground message
      _showLocalNotification(message);
    });
  }

  void _setupBackgroundMessageHandler() {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  void _setupOnMessageOpenedApp() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App opened from notification: ${message.notification?.title}');
      // Handle when app is opened from notification
      _handleNotificationTap(message);
    });
  }

  Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    print('Background message received: ${message.notification?.title}');
    // Handle background message
  }

  void _showLocalNotification(RemoteMessage message) {
    // Implement local notification display
    final notification = message.notification;
    if (notification != null) {
      print('Notification Title: ${notification.title}');
      print('Notification Body: ${notification.body}');
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    // Handle notification tap
    final data = message.data;
    if (data['type'] == 'task') {
      final taskId = data['task_id'];
      // Navigate to task detail page
    } else if (data['type'] == 'report') {
      final reportId = data['report_id'];
      // Navigate to report detail page
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  Future<void> deleteToken() async {
    await _messaging.deleteToken();
    print('FCM token deleted');
  }
}