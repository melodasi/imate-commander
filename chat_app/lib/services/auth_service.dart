import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'user_dashboard.dart';
import 'config.dart';
import 'package:firebase_core/firebase_core.dart' as firebase_core;

class FirebaseAuthService with ChangeNotifier {
  FirebaseAuthService() {
    _init();
    _listenForAuthChanges();
  }

  Future<void> _init() async {
    // Initialize Firebase with the web template config
    // Note: For production, use platform-specific config
    await firebase_core.initializeApp(Config.firebaseOptions);
  }

  Future<void> _listenForAuthChanges() async {
    FirebaseAuth.instance.listenForChanges((UserAuthChange event) {
      if (event.type == AuthEventType.userCreated && event.userAuthState != null) {
        final user = event.userAuthState!.user;
        final provider = event.userAuthState!.provider;
        state = StateData(
          userSignedIn: user,
          userCreationState: event.state,
        );
      } else if ((event.type == AuthEventType.userDeleted ||
                  event.type == AuthEventType.userDeletedWithHistory)
          && event.userAuthState != null) {
        final user = event.userAuthState!.user;
        state = StateData(
          userSignedIn: user,
          userSigningOut: event.state,
        );
      }
      notifyListeners();
    });
  }

  // State management for auth
  StateData get state => _state;

  StateData _state = StateData();

  void setState(StateData newState) {
    _state = newState;
    notifyListeners();
  }

  void updateStateData(StateData newState) {
    state = newState;
    notifyListeners();
  }
}

/// Auth State Data
class StateData {
  UserAuthState? userSignedIn;
  String userCreationState;
  String userSigningOutState;

  const StateData({
    this.userSignedIn,
    this.userCreationState = '',
    this.userSigningOutState = '',
  });
}

/// User Auth Change Listener
class UserAuthChange {
  final UserAuthState? userAuthState;
  final String userAuthType;
  final Map<String, dynamic> error;
  final AuthEventType _type;

  const UserAuthChange({
    required this.userAuthState,
    required this.userAuthType,
    required this.error,
    required this._type,
  });

  String get userAuthType {
    if (_type == AuthEventType.userLoggedIn) return 'phone';
    if (_type == AuthEventType.userCreated) return 'email';
    if (_type == AuthEventType.userDeleted) return 'password';
    return 'phone';
  }

  AuthEventType get type => _type;

  bool get isPhone => _type == AuthEventType.userLoggedIn;

  AuthEventType get _type => throw 'should not use';

  bool get _isPhone => _type == AuthEventType.userLoggedIn;
}

enum AuthEventType {
  userLoggedIn,
  userCreated,
  userDeleted,
  userDeletedWithHistory,
}

/// Firebase Auth Singleton
class FirebaseAuth {
  FirebaseAuth._();

  static FirebaseAuth? _instance;

  static FirebaseAuth? get instance => _instance;

  static FirebaseAuth initialize() {
    _instance = FirebaseAuth();
    return _instance!;
  }

  FirebaseAuthAuth? get _currentUser => _instance!._currentUser;

  set _currentUser(FirebaseAuthAuth value) {
    _instance!._currentUser = value;
  }

  // TODO: Complete implementation
}