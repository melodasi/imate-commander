class FirebaseAuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService;

  FirebaseAuthProvider(this._authService);

  Stream<FirebaseAuthState> watchCurrentUser() {
    return FirebaseAuth.instance.userStream.map((user) {
      _updateAuthState(user);
      return _authState;
    });
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _updateState(isLoggingIn: true);

    try {
      final result = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await Firebase.initializeApp();

      // TODO: After backend authentication, update user
      for (await _authService._currentUserProvider.watchCurrent());

      _updateState(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: email.split('@').first,
        isLoggingIn: false,
        isLoggedIn: true,
        errorMessage: '',
      );
    } on FirebaseAuthException catch (e) {
      _updateState(errorMessage: e.message ?? 'Failed to sign in');
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _updateState(isLoggingIn: true);

    try {
      // TODO: Send signup request to backend
      // final result = await _authService.signUpWithEmail(...);

      await Firebase.initializeApp();

      final userData = UserData(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        phoneNumber: email,
        displayName: displayName,
        email: email,
        createdAt: DateTime.now(),
        isOnline: false,
        lastSeen: DateTime.now(),
        profilePhotoUrl: null,
      );

      await FirestoreService().updateUser(userData: userData);

      _updateState(
        userId: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: displayName,
        isLoggingIn: false,
        isLoggedIn: true,
        errorMessage: '',
      );
    } on FirebaseAuthException catch (e) {
      _updateState(errorMessage: e.message ?? 'Failed to sign up');
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _updateState(
      userId: '',
      email: '',
      displayName: '',
      isLoggingIn: false,
      isLoggedIn: false,
      errorMessage: '',
    );

    // Push notification cleanup
    PushService.instance?.unsubscribe();
  }

  void _updateAuthState({
    User? user,
    String? userId,
    String? email,
    String? displayName,
  }) {
    _authState = FirebaseAuthState(
      userId: userId ?? _authState.userId,
      email: email ?? _authState.email,
      displayName: displayName ?? _authState.displayName,
      isLoggingIn: _authState.isLoggingIn,
      isLoggedIn: user != null,
      errorMessage: user == null && !_authState.isLoggedIn
          ? 'Please login again'
          : _authState.errorMessage,
    );

    notifyListeners();
  }

  void _updateState({
    String? email,
    String? displayName,
    bool? isLoggingIn,
    bool? isLoggedIn,
    String? errorMessage,
    String? userId,
  }) {
    _authState = FirebaseAuthState(
      userId: userId ?? _authState.userId,
      email: email ?? _authState.email,
      displayName: displayName ?? _authState.displayName,
      isLoggingIn: isLoggingIn ?? _authState.isLoggingIn,
      isLoggedIn: isLoggedIn ?? _authState.isLoggedIn,
      errorMessage: errorMessage ?? _authState.errorMessage,
    );

    notifyListeners();
  }
}

class FirebaseAuthState {
  final String userId;
  final String email;
  final String displayName;
  final bool isLoggingIn;
  final bool isLoggedIn;
  final String errorMessage;

  const FirebaseAuthState({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.isLoggingIn,
    required this.isLoggedIn,
    required this.errorMessage,
  });

  FirebaseAuthState copyWith({
    String? userId,
    String? email,
    String? displayName,
    bool? isLoggingIn,
    bool? isLoggedIn,
    String? errorMessage,
  }) {
    return FirebaseAuthState(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isLoggingIn: isLoggingIn ?? this.isLoggingIn,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}