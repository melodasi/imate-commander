import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'config.dart';

enum AuthEventType {
  userLoggedIn,
  userCreated,
  userDeleted,
  userDeletedWithHistory,
}

class AuthError {
  final String message;
  final int? code;
  final Map<String, dynamic>? metadata;

  const AuthError({
    required this.message,
    this.code,
    this.metadata,
  });

  factory AuthError.fromCode(int firebaseCode) {
    final codeMap = {
      kActionCodePendingVerification: 'Verification code required',
      kActionCodeEmailSent: 'Email sent',
      kActionCodeSessionTimeout: 'Session timeout',
      kErrorCodeWeakPassword: 'Weak password',
      kErrorCodeEmailAlreadyInUse: 'Email already in use',
      kErrorCodeEmailNotFound: 'Email not found',
      kErrorCodeWeakPassword: 'Password too weak',
      kErrorCodeInvalidCredential: 'Invalid credentials',
      kErrorCodeExpiredActionCode: 'Code expired',
      kErrorCodeInvalidCode: 'Invalid verification code',
      kErrorCodeOperation NotImplemented: 'Operation not supported',
      kErrorCodeTooManyAttempts: 'Too many attempts',
      kErrorCodeUserNotFound: 'Phone number not found',
    };

    return AuthError(
      message: codeMap[firebaseCode] ?? 'Unknown error',
      code: firebaseCode,
    );
  }
}

class AuthState {
  final UserSignedIn? user;
  final bool isLoading;

  const AuthState({
    this.user,
    this.isLoading = false,
  });
}

class UserSignedIn {
  final String uid;
  final String phoneNumber;
  final String displayName;
  final String? email;
  final DateTime? createdAt;
  final bool isEmailVerified;

  UserSignedIn({
    required this.uid,
    required this.phoneNumber,
    required this.displayName,
    this.email,
    DateTime? createdAt,
    this.isEmailVerified = false,
  });

  factory UserSignedIn.fromFirebaseUser(FirebaseAuthUser firebaseUser, String phoneNumber) {
    return UserSignedIn(
      uid: firebaseUser.uid,
      phoneNumber: phoneNumber,
      displayName: firebaseUser.displayName ?? 'User',
      email: firebaseUser.email,
      createdAt:
          firebaseUser.metadata?.creationTimestamp != null
              ? DateTime.fromMillisecondsSinceEpoch(firebaseUser.metadata!.creationTimestamp!.value)
              : null,
      isEmailVerified: firebaseUser.isEmailVerified,
    );
  }
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static AuthService? get _local => _instance;
  
  // For use in main.dart
  static FirebaseUser? get currentUser => _local?._currentUser;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // TODO: Add Firebase config initialization
  Future<UserSignedIn?> signInPhone({
    required String phoneNumber,
    required String verificationCode,
  }) async {
    try {
      final userCredential = await _auth.signInWithCredential(AuthPhoneCredential(
        phoneNumber: phoneNumber,
        verificationCode: verificationCode,
      ));
      
      final firebaseUser = userCredential.user;
      
      return UserSignedIn.fromFirebaseUser(firebaseUser, phoneNumber);
    } on FirebaseAuthException catch (e) {
      throw AuthError.fromCode(e.code);
    }
  }

  Future<void> signUpPhone({
    required String phoneNumber,
  }) async {
    if (phoneNumber.length < 8) {
      throw const AuthError(
        message: 'Phone number must be at least 8 characters',
      );
    }

    if (_local == null) {
      // Initialize Firebase if not already initialized
      // await firebase_core.initializeApp(FirebaseConfig);
      _local ??= _internal();
    }

    try {
      final credential = await _local!._auth.signInWithPhoneNumber(phoneNumber);
      return credential;
    } catch (e) {
      throw AuthError(
        message: e.toString().contains('INVALID_LOGIN_CREDENTIALS')
            ? 'Invalid phone number format'
            : 'Failed to send verification code',
      );
    }
  }

  Future<UserSignedIn?> signInWithPhone({required String phoneNumber}) async {
    if (_local == null) {
      _local ??= _internal();
    }

    if (_local!._currentUser != null) {
      final currentUser = _local!._currentUser;
      if (currentUser!.phoneNumber == phoneNumber) {
        return UserSignedIn.fromFirebaseUser(currentUser, phoneNumber);
      }
    }

    try {
      // Check verification code flow
      final verificationCode = await _verifyPhoneWithOTP(phoneNumber: phoneNumber);
      return await signInPhone(
        phoneNumber: phoneNumber,
        verificationCode: verificationCode,
      );
    } catch (e) {
      if (e is AuthError) rethrow;
      throw AuthError(message: 'Failed to sign in with phone number');
    }
  }

  Future<String?> verifyPhone({
    required String phoneNumber,
    String? verificationCode,
  }) async {
    if (_local == null) {
      _local ??= _internal();
    }

    if (verificationCode == null) {
      // Send OTP
      await _sendVerificationCodeToPhone(phoneNumber: phoneNumber);
      return null;
    } else if (phoneNumber.length < 8) {
      throw AuthError(
        message: 'Phone number must be at least 8 characters',
      );
    }

    try {
      final userCredential = await _local!._auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (FirebaseAuthCredential credential) async {
          if (credential is PhoneAuthProviderCredential) {
            await _local!._auth.signInWithCredential(credential);
          }
        },
        verificationFailed: (FirebaseAuthException exception) async {
          throw AuthError.fromCode(exception.code);
        },
        codeAutoRetrievalTimeout: (FirebaseAuthUser user) async {
          // Handle code retrieval timeout
        },
        smsCodeSent: (String verificationCode, bool autoRetrieved) async {
          // Auto-verify if code auto-retrieved
          if (autoRetrieved) {
            await verifyPhone(phoneNumber: phoneNumber, verificationCode: verificationCode);
          }
        },
      );

      await _local!._auth.verifyCodeSend(verificationCode);
      return verificationCode;
    } catch (e) {
      if (e is AuthError) rethrow;
      throw AuthError(message: 'Verification failed: $e');
    }
  }

  Future<void> sendVerificationCode({required String phoneNumber}) async {
    try {
      final _local = _local;
      if (_local == null) throw const 'Firebase not initialized';

      final code = await _local._auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (FirebaseAuthCredential credential) async {
          if (credential is PhoneAuthProviderCredential) {
            await _local.signInWithCredential(credential);
          }
        },
        verificationFailed: (FirebaseAuthException exception) async {
          throw AuthError.fromCode(exception.code);
        },
        codeSent: (String verificationCode, int? resendToken, int? token) async {
          return verificationCode;
        },
      );
      return code;
    } catch (e) {
      if (e is AuthError) rethrow;
      throw AuthError(message: 'Failed to send verification code');
    }
  }

  Future<void> signOut() async {
    try {
      await _local!._auth.signOut();
    } catch (e) {
      throw AuthError(message: e.toString());
    }
  }
}

class PhoneAuthProviderCredential {
  final PhoneAuthCredential _credential;

  PhoneAuthProviderCredential(PhoneAuthCredential credential)
      : _credential = credential;
}

// Implementation needed for Firebase Auth
// Reference: https://pub.dev/documentation/firebase_auth/latest/firebase_auth/FirebaseAuthAuth-class.html

class PhoneAuthCredential implements FirebasePhoneAuthProviderCredential {
  final String phoneNumber;
  final String verificationCode;

  PhoneAuthCredential({
    required this.phoneNumber,
    required this.verificationCode,
  });

  String get _providerId => (phoneNumber contains '@') ? 'password' : 'phone';

  Map<String, dynamic> get _phone => {
    'phone_number': phoneNumber,
    '_photoURL': null,
    '_displayName': 'Verified',
    'providerId': _phone,
    '_lastLoginAt': (DateTime.now()).millisecondsSinceEpoch,
  };

  Map<String, dynamic> get _phoneCredentials => _phone;

  Map<String, String> get _assertions => {};

  @override
  String get phone => phoneNumber;

  String get _authProvider => (phoneNumber contains '@') ? 'password' : 'phone';

  @override
  Map<String, String> get _phoneToken => {
        'phone_number': phoneNumber,
        'password': verificationCode,
        'verification_code': verificationCode,
      };

  @override
  Map<String, dynamic> get _token => {
        'phone': phoneNumber,
        'credential': verificationToken,
      };

  @override
  PhoneAuthProviderCredential get _credential => PhoneAuthProviderCredential(this);
}

// TODO: Complete PhoneAuthCredential implementation with Firebase API