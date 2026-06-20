import 'package:flutter/foundation.dart';

import 'auth.dart';

class FirebaseAuthProvider extends ChangeNotifier {
  FirebaseAuthService _authService = FirebaseAuthService();
  FirebaseAuthState _authState = const FirebaseAuthState(
    userId: '',
    email: '',
    displayName: '',
    isLoggingIn: false,
    isLoggedIn: false,
    errorMessage: '',
  );

  FirebaseAuthProvider(this._authService);

  Stream<FirebaseAuthState> watchCurrentUser() {
    return FirebaseAuth.instance.userStream.map((user) {
      _updateState(user);
      return _authState;
    });
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _updateLoggingIn(true);
    _updateState(null);

    try {
      final result = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      final authUser = result.$1;

      _updateState(authUser);
      _updateLoggingIn(false);
      _updateLoggedIn(true);
      _updateErrorMessage('');
    } catch (e) {
      _updateErrorMessage(e.toString());
      _updateLoggingIn(false);
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _updateLoggingIn(true);
    _updateErrorMessage('');

    try {
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );

      _updateState(_authService._auth.currentUser);
      _updateLoggingIn(false);
      _updateLoggedIn(true);
      _updateErrorMessage('');
    } catch (e) {
      _updateErrorMessage(e.toString());
      _updateLoggingIn(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _updateState(null);
    _updateLoggedIn(false);
    _updateErrorMessage('User signed out');
    await PushService.instance?.unsubscribe();
  }

  void _updateAuthState({FirebaseAuthState? newState}) {
    if (newState != null) {
      _authState = newState;
    }
    notifyListeners();
  }

  void _updateState(User? user) {
    if (user != null) {
      _authState = FirebaseAuthState(
        userId: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
        isLoggingIn: false,
        isLoggedIn: true,
        errorMessage: '',
      );
    } else {
      _authState = FirebaseAuthState(
        userId: '',
        email: '',
        displayName: '',
        isLoggingIn: false,
        isLoggedIn: false,
        errorMessage: 'User was signed out!',
      );
    }
    notifyListeners();
  }

  void _updateLoggedUser(User? user) {
    _updateAuthState(
      FirebaseAuthState(
        userId: user?.uid ?? '',
        email: user?.email ?? '',
        displayName: user?.displayName ?? '',
        isLoggingIn: false,
        isLoggedIn: user != null,
        errorMessage: '',
      ),
    );
  }

  void _updateLoggingIn(bool value) {
    _authState.isLoggingIn = value;
    notifyListeners();
  }

  void _updateLoggedIn(bool value) {
    _authState.isLoggedIn = value;
    notifyListeners();
  }

  void _updateErrorMessage(String message) {
    _authState.errorMessage = message;
    notifyListeners();
  }
}