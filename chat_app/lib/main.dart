import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/auth_provider.dart';
import 'services/firebase.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize Firebase
  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Stream<FirebaseAuthState>? get authState => context.watch<FirebaseAuthState>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PushService()),
        ChangeNotifierProvider(create: (_) => FirebaseAuthProvider()),
        StreamProvider(
          create: (context) => context.read<FirebaseAuthProvider>().watchCurrentUser(),
        ),
      ],
      child: MaterialApp(
        title: 'WhatsApp-like Chat App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
        ),
        home: const ChatApp(),
      ),
    );
  }
}

class FirebaseAuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService;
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
    // Listen to auth state changes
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

    final result = await _authService.signInWithEmail(
      email: email,
      password: password,
    );

    final authUser = result.$1;
    final validationFn = result.$2;

    if (validationFn(authState.errorMessage) == 'Auth successful') {
      final userData = await _currentUserProvider.getUserOrCreateByCredentials(
        email,
        password,
      );

      _updateState(authUser);
      _updateLoggingIn(false);
      _updateLoggedIn(true);
      _updateErrorMessage('');
    } else {
      _updateErrorMessage('Invalid email or password');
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

    final result = await _authService.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );

    final authUser = result.$1;
    final validationFn = result.$2;

    if (validationFn(authState.errorMessage) == 'Auth successful') {
      final userData = await _currentUserProvider.createUser(
        email: email,
        password: password,
        displayName: displayName,
      );

      _updateState(authUser);
      _updateLoggingIn(false);
      _updateLoggedIn(true);
      _updateErrorMessage('');
    } else {
      _updateErrorMessage(validationFn(authState.errorMessage));
      _updateLoggingIn(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _updateState(null);
    _updateLoggedIn(false);
    _updateErrorMessage('');
    await PushService.instance?.unsubscribe();
  }

  void _updateAuthState({User? user, String? email, String? displayName}) {
    _authState = FirebaseAuthState(
      userId: _authState.userId,
      email: email ?? _authState.email,
      displayName: displayName ?? _authState.displayName,
      isLoggingIn: false,
      isLoggedIn: user != null,
      errorMessage: user == null && !authState.isLoggedIn ? 'Please login again' : '',
    );

    notifyListeners();
  }

  void updateAuthState(User user) {
    _updateAuthState(
      user: user,
      email: _authState.email,
      displayName: _authState.displayName,
    );
  }

  void _updateState(User? user) {
    _authState = FirebaseAuthState(
      userId: user?.uid ?? '',
      email: _authState.email,
      displayName: _authState.displayName,
      isLoggingIn: false,
      isLoggedIn: user != null,
      errorMessage: user == null && !authState.isLoggedIn ? 'Please login again' : '',
    );
    notifyListeners();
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
}

export 'package:firebase_auth/firebase_auth.dart';
export 'package:firebase_core/firebase_core.dart';