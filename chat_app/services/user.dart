class User {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final DateTime? metadata;

  const User({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.metadata,
  });

  factory User.fromUserAuth(UserAuth user) {
    return User(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoURL: user.photoURL,
      metadata: user.metadata?.lastModifiedAt,
    );
  }
}

class UserCredential {
  final User? user;
  final String? operation;

  UserCredential({
    required this.user,
    this.operation,
  });

  UserCredential.password({
    required this.operation,
  }) : user = null;

  UserCredential.verify({
    required this.operation,
  }) : user = null;

  UserCredential.verifyPassword({
    required this.operation,
  }) : user = null;

  UserCredential.reauthenticate({
    User? user,
  }) : operation = null;

  UserCredential.signIn({
    required String email,
    required String password,
    String? displayName,
    String? phone,
    String? phoneNumber,
  }) : this._({
          email: this.email,
          password: this.password,
          displayName: displayName,
          phone: phone,
          phoneNumber: phoneNumber,
        });

  UserCredential.createUser({
    required String email,
    required String password,
    String? displayName,
    String? photoURL,
  }) : this._({
          uid: '',
          email: this.email,
          displayName: displayName,
          photoURL: photoURL,
        });

  UserCredential.signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
    DateTime? metadata,
  }) : uid = '',
        operation = 'password',
        user = User.fromUserAuth(this),
        _validateEmail(email == null ? '' : email),
        _setPassword(email, password),
        _setMetadata(metadata);

  UserCredential.signInWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) : uid = '',
        operation = 'email',
        user = User.fromUserAuth(this);

  UserCredential._({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
    this.metadata,
  });

  String? Function(String?)? _validateEmail(String? value) {
    // Placeholder for email validation
    return value;
  }

  void _setPassword(String email, String password) {
    // Placeholder for password setting
  }
}

class UserCredentialProvider {
  static List<UserCredential> _credentials = [];

  static Future<UserCredential> getUserOrCreateByCredentials({
    required String email,
    required String password,
  }) async {
    // Find by credentials
    for (final credential in _credentials) {
      if (credential.email == email && credential.password == password) {
        return credential;
      }
    }

    // No credentials found, create new
    _credentials.add(UserCredential.signInWithEmail(
      email: email,
      password: password,
      displayName: email,
    ));

    return _credentials.last;
  }

  Future<UserCredential> createUser({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _credentials.add(UserCredential.createUser(
      email: email,
      password: password,
      displayName: displayName,
    ));
    return _credentials.last;
  }
}

class UserAuth {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final DateTime? metadata;

  const UserAuth({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
    this.metadata,
  });

  factory UserAuth.fromUserAuth(UserAuth user) {
    return UserAuth(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoURL: user.photoURL,
      metadata: user.metadata,
    );
  }
}