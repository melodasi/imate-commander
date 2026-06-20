// Firebase Configuration for Chat App
class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
  });

  factory FirebaseOptions.fromJson(Map<String, dynamic> json) {
    return FirebaseOptions(
      apiKey: json['apiKey'] as String,
      appId: json['appId'] as String,
      messagingSenderId: json['messagingSenderId'] as String,
      projectId: json['projectId'] as String,
      storageBucket: json['storageBucket'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apiKey': apiKey,
      'appId': appId,
      'messagingSenderId': messagingSenderId,
      'projectId': projectId,
      'storageBucket': storageBucket,
    };
  }
}

// Configuration settings
class Config {
  static const String firebaseAppId = '1:263189589855:android:c2e19c935446a51e'; // TODO: Update with actual appId
  static const String projectId = 'mate-commander'; // TODO: Replace with actual project ID
  static const String defaultHost = '192.168.3.62';
  static const int defaultPort = 80;

  static FirebaseOptions firebaseOptions = const FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: '1:263189589855:android:c2e19c935446a51e',
    messagingSenderId: '263189589855',
    projectId: 'mate-commander', // TODO: Replace with actual
    storageBucket: 'gs://mate-commander.appspot.com',
  );

  // Initialize Firebase in main()
  static Future<void> initFirebase() async {
    // await Firebase.initializeApp(
  }
}