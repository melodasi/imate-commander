import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

import 'firebase.dart';
import 'user.dart';

class FirebaseAuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  
  Stream<String?> get _authStateChanges => _auth.authStateChanges.map((user) {
          String? state;
          if (user != null) {
            state = 'User authenticated: ${user.email}';
          } else {
            state = 'User signed out';
          }
          return state;
        });

  Future<(User? auth, String? state)> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final creds = UserCredential(
        user: UserCredential(
          uid: '',
          displayName: '',
        )..password = password,
      );

      await creds.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final authUser = creds.user;
      state = 'Auth successful';
      
      return (authUser, state);
    } on FirebaseAuthException catch (e) {
      state = e.code;
      throw e;
    }
  }

  Future<(User? auth, String? state)> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user profile
      await _auth.currentUser?.updateDisplayName(displayName);

      final authUser = _auth.currentUser;
      if (authUser == null) throw Exception('No user created');

      state = 'Auth successful';
      
      return (authUser, state);
    } on FirebaseAuthException catch (e) {
      state = e.code;
      throw e;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = 'User signed out';
  }

  void setState(String? state) {
    FirebaseAuth.instance.authStateChanges.listen((user) {
      // Called when auth state changes
    });
  }

  Stream<String?> watchAuthState() {
    return _authStateChanges;
  }

  Stream<User?> watchCurrentUser() {
    return _authStateChanges.map((state) {
      // Convert state to User object
      try {
        // This would need to be mapped from auth state
        return user;
      } catch (e) {
        return null;
      }
    });
  }
}