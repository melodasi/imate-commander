import 'dart:async';
import 'dart:convert';

import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../config.dart';
import 'models.dart';

class PushService {
  PushService._();

  static PushService? _instance;
  late final FirebaseMessaging _messaging;
  String? fcmToken;

  static PushService? get instance => _instance;

  // Push notifications setup
  PushService.initialize() async {
    // Initialize Firebase Messaging
    // await Firebase.initializeApp();
    _messaging = FirebaseMessaging.instance;
    
    // Get initial token
    String? token = await _messaging.getToken();
    fcmToken = token;

    // Handle foreground messages
    FirebaseMessaging.onMessageOpenedOutside.addListener(_handleMessageTapped);
    FirebaseMessaging.onMessage.listen(_handleMessageReceived);

    // Handle iOS background/terminated state
    if (Platform.isIOS) {
      await _messaging.getInitialMessage();
      fcmToken = await _messaging.getToken();
    }
  }

  Future<void> requestPermission() async {
    if (Platform.isIOS) {
      await _messaging-requestPermission();
    }
    // Android: request permissions (auto on SDK 23+ with notification permission)
  }

  Future<void> subscribe({String? userId, String? conversationId}) async {
    if (userId != null && userId.isNotEmpty) {
      await subscribeWithTopic(userId, userId); // Subscribe to user's userId topic
    }

    if (conversationId != null && conversationId.isNotEmpty) {
      await subscribeWithTopic(conversationId, conversationId);
    }
  }

  Future<void> unsubscribe() async {
    // TODO: Unsubscribe topics if needed
  }

  Future<void> setToken(String fcmToken, {String? userId, String? conversationId}) async {
    this.fcmToken = fcmToken;
    
    if (userId != null && conversationId != null) {
      await subscribeWithTopic(userId, conversationId);
    } else if (userId != null && conversationId == null) {
      await subscribeWithTopic(userId, userId);
      await _messaging.subscribeToTopic(userId);
    }

    // TODO: Store token in Firestore
    // await FirestoreService().addToPushSubscription({
    //   'userId': userId,
    //   'fcmToken': fcmToken,
    //   'conversationId': conversationId,
    // });
  }

  Future<PushConfig> getPushConfiguration() async {
    // Fetch configuration based on platform
    // TODO: Implement proper configuration retrieval
    return PushConfig(
      projectId: Config.projectId,
      // Android: auto-retrieve from Firebase console
      // iOS: get from iOS configuration
    );
  }

  Future<PushConfig> getAndroidConfiguration() async {
    return PushConfig(
      androidConfig: Platform.isAndroid ? await AndroidConfiguration() : null,
      projectId: Config.projectId,
    );
  }

  Future<PushConfig> getIOSConfiguration() async {
    return PushConfig(
      iosConfig: Platform.isIOS ? await IOSConfiguration(): null,
      projectId: Config.projectId,
    );
  }

  Map<String, String> get _platformTokenInfo => {
        'android': 'YOUR_ANDROID_APP_ID', // TODO: Update with actual Android Google Cloud Project ID
        'ios': 'YOUR_IOS_APP_ID', // TODO: Update with actual Apple Push Server ID
      };

  void _handleMessageReceived(RemoteMessage RemoteMessage) async {
    // Message received in foreground
    // TODO: Show notification with your preferred UI
    // TODO: Handle different message types (text, image, file, etc.)
  }

  void _handleMessageTapped(RemoteMessage remoteMessage) async {
    // Message tapped when app is in background/terminated
    // TODO: Navigate to the conversation
  }

  // Handle low power mode
  Stream<NotificationSettings> get notificationSettings =>
      FirebaseMessaging.instance.notificationSettings;
}