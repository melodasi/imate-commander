import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../config.dart';
import 'models.dart';

/// Firestore Service for managing messaging data
class FirestoreService with ChangeNotifier {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  // Collections
  static const String _usersCollection = 'users';
  static const String _messagesCollection = 'messages';
  static const String _conversationsCollection = 'conversations';
  static const String _sessionsCollection = 'sessions';
  static const String _pushSubscriptions = 'push_subscriptions';

  StreamSubscription? _messageStream;
  StreamSubscription? _userStream;
  StreamSubscription? _conversationStream;

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // For main.dart compatibility
  static FirestoreService? get _local => _instance;
}

class FirestoreService {
  // Collection references
  CollectionReference get _users => _db.collection(_usersCollection);
  CollectionReference get _messages => _db.collection(_messagesCollection);
  CollectionReference get _conversations => _db.collection(_conversationsCollection);
  CollectionReference get _sessions => _db.collection(_sessionsCollection);
  
  // TODO: Add push notifications handling
}

// Helper functions
class FirestoreHelper {
  static Map<String, dynamic> _buildUserData(UserData userData) {
    return {
      'userId': userData.userId,
      'phoneNumber': userData.phoneNumber,
      'displayName': userData.displayName,
      'profilePhotoUrl': userData.profilePhotoUrl,
      'email': userData.email,
      'createdAt': _buildTimestamp(userData.createdAt),
      'isOnline': userData.isOnline,
      'lastSeen': userData.lastSeen,
    };
  }

  static Timestamp _buildTimestamp(DateTime timestamp) {
    return Timestamp.fromDate(timestamp);
  }

  static String? _toDateOrNull(DateTime? timestamp) {
    return timestamp?.toIso8601String();
  }
}

// TODO: Implement message helper and other service methods