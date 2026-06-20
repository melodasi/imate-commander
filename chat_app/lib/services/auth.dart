import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config.dart';
import 'models.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  FirebaseAuthService._();

  // Get current auth state
  User? get currentUser => _auth.currentUser;

  FirebaseAuthService.initialize() async {
    // Firebase already initialized in main.dart
  }

  // Sign User in with email/password
  Future<(User?, String Function(bool, String))> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // TODO: Validate email/password
      // TODO: Call backend API for authentication
      
      // For now, return a mock user
      final userData = UserData(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        phoneNumber: email,
        displayName: email.split('@').first,
        email: email,
        createdAt: DateTime.now(),
        isOnline: false,
        lastSeen: DateTime.now(),
        profilePhotoUrl: null,
        password: password,
      );

      final user = await _currentUserProvider
          .getUserOrCreateByCredentials(email, password);
      
      return (user, _validateAuthResponse);
    } on FirebaseAuthException catch (e) {
      return (_extractFirebaseAuthError(e), _validateAuthResponse);
    }
  }

  // Sign Up with email/password
  Future<(User?, String Function(bool, String))> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // TODO: Validate email/password/displayName
      // TODO: Call backend API to create user

      final userData = UserData(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        phoneNumber: email,
        displayName: displayName,
        email: email,
        createdAt: DateTime.now(),
        isOnline: false,
        lastSeen: DateTime.now(),
        profilePhotoUrl: null,
        password: password,
      );

      final user = await _currentUserProvider
          .createTempUserForAuthentication(email, password);
      
      // TODO: Create user profile in Firestore
      final docRef = await _db.collection('users').doc(user.uid).set({
        'userId': user.uid,
        'phoneNumber': email,
        'displayName': displayName,
        'email': email,
        'createdAt': _buildTimestamp(DateTime.now()),
        'isOnline': false,
        'lastSeen': _buildTimestamp(DateTime.now()),
        'profilePhotoUrl': null,
        'password': password,
        'authProvider': 'email',
      });

      final _user = UserData.fromJson(docRef.data()!);
      _user.userId = docRef.id;
      _user.uid = user.uid;

      return (_user, _validateAuthResponse);
    } on FirebaseAuthException catch (e) {
      return (_extractFirebaseAuthError(e), _validateAuthResponse);
    }
  }

  // TODO: Implement SMS authentication
  Future<(User?, String Function(bool, String))> signInWithSms({
    required String phoneNumber,
    required String smsCode,
  }) async {
    // TODO: Implement SMS authentication
    // Send SMS code if needed
    // Verify code
    return (null, _validateAuthResponse);
  }

  // TODO: Implement Phone number authentication
  Future<(User?, String Function(bool, String))> signInWithPhoneNumber({
    required String phoneNumber,
  }) async {
    // Send SMS verification code
    // TODO: Implement
    return (null, _validateAuthResponse);
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Failed to sign out: $e';
    }
  }

  // Change email
  Future<bool> changeEmail({
    required String newEmail,
    required String password,
  }) async {
    try {
      // Change email in auth
      final user = _currentUserProvider.getUser();

      // TODO: Call backend to update user email
      // await backend.changeEmail(oldEmail, newEmail, oldPassword);

      // Update email in Firestore
      await _db.collection('users').doc(user.uid).update({
        'email': newEmail,
      });

      return true;
    } catch (e) {
      rethrow;
    }
  }

  // Change Password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
    required String email,
  }) async {
    try {
      // TODO: Call backend to change password
      // final result = await backend.updatePassword(email, oldPassword, newPassword);

      return true;
    } catch (e) {
      rethrow;
    }
  }

  // Get auth response result handler
  String _validateAuthResponse(bool isSuccess, String message,
          [String? email]) {
    if (isSuccess) {
      return 'Auth successful';
    }

    return _validateAuthEmailFormat(email);
  }

  String Function(bool, String)? _validateAuthResponse;

  String _validateAuthEmailFormat([String? email]) {
    if (email == null || email.isEmpty) {
      return 'Email required';
    } else if (!email.contains('@')) {
      return 'Invalid email format';
    } else if (!email.contains('.')) {
      return 'Invalid email domain';
    }

    return 'Auth failed: ${email}';
  }

  /// Extract Firebase Auth error message
  String _extractFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-disabled':
        return 'Invalid login information';
      case 'invalid-email':
        return 'The email address is not a valid email';
      case 'invalid-username':
        return 'The username is not a valid login or must be 6 characters minimum';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'email-already-in-use':
        return 'The email is already registered';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'user-not-found':
        return 'User with email not found';
      case 'wrong-password':
        return 'Password is incorrect for this user';
      case 'user-token-not-valid':
        return 'User token not valid';
      case 'user-token-has-expired':
        return 'User token has expired, please login again';
      case 'user-token-revoked':
        return 'User token revoked, please login again';
      default:
        return 'An error occurred during authentication';
    }
  }

  /// Build timestamp for Firestore
  Timestamp _buildTimestamp(DateTime timestamp) {
    return Timestamp.fromDate(timestamp);
  }

  /// TODO: Helper to extract UserData from Firestore
  UserData? _convertFirestoreSnapshot(DocumentSnapshot snapshot) {
    if (!snapshot.exists) return null;
    
    final data = snapshot.data() as Map<String, dynamic>?;
    if (data == null) return null;
    
    return UserData.fromJson(data).copyWith(
      userId: snapshot.id,
    );
  }

  /// Check if app is in foreground
  bool get isInForeground => FirebaseMessaging.instance.isForeground;
}