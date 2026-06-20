import 'package:firebase_messaging/firebase_messaging.dart';

class PushService {
  static PushService? _instance;
  FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  PushService._();
  
  static PushService get instance {
    if (_instance == null) {
      _instance = PushService._();
    }
    return _instance;
  }

  Future<void> initialize() async {
    // Request permissions
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
      
      // Get the token
      final token = await _firebaseMessaging.getToken();
      print('Received FCM token: $token');
      
      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Foreground: ${message.notification?.title}');
      });

      // Handle deleted messages
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('Opened app with notification press: ${message.notification?.title}');
      });
    }
  }

  Future<void> unsubscribe() async {
    try {
      await _firebaseMessaging.deleteToken();
      print('Token deleted');
    } catch (e) {
      print('Error deleting token: $e');
    }
  }
}