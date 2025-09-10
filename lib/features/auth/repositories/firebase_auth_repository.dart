import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';
import 'package:luwas_travel_app/features/auth/models/failure.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _firebaseAuth;

  // v7: singleton + initialize once
  static final GoogleSignIn _gs = GoogleSignIn.instance;
  static bool _initialized = false;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _gs.initialize(); // plist/json carries platform config
    _initialized = true;
  }

  FirebaseAuthRepository({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Future<User> logInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final e = email.trim();
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: e,
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Failure('An error occurred. Please try again later.', code: 'user-null');
      }
      return user;
    } on FirebaseAuthException catch (err) {
      switch (err.code) {
        case 'invalid-credential':
        case 'invalid-email':
        case 'user-not-found':
        case 'wrong-password':
          throw Failure('Incorrect username or password.', code: err.code);
        case 'user-disabled':
          throw Failure('User disabled.', code: err.code);
        case 'too-many-requests':
          throw Failure('Too many failed login attempts. Please try again later.', code: err.code);
        default:
          throw Failure('An error occurred. Please try again later.', code: err.code);
      }
    }
  }

  @override
  Future<User> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final e = email.trim();
    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: e,
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Failure('An error occurred during sign up. Please try again later.', code: 'user-null');
      }
      return user;
    } on FirebaseAuthException catch (err) {
      switch (err.code) {
        case 'email-already-in-use':
          throw Failure('The email address is already in use.', code: err.code);
        case 'invalid-email':
          throw Failure('The email address is invalid.', code: err.code);
        case 'weak-password':
          throw Failure('The password is too weak.', code: err.code);
        default:
          throw Failure('An error occurred during sign up. Please try again later.', code: err.code);
      }
    }
  }

  @override
  Future<User?> signInWithGoogle() async {
    await _ensureInitialized();
    try {
      // 1) Attempt silent/lightweight
      GoogleSignInAccount? account = await _gs.attemptLightweightAuthentication();

      // 2) If not signed in, present UI when supported
      if (account == null && _gs.supportsAuthenticate()) {
        account = await _gs.authenticate(); // returns null on cancel
      }

      if (account == null) return null;

      // 3) Firebase credential (ID token is sufficient)
      final tokens = await account.authentication;
      final idToken = tokens.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Failure('Google authentication failed. Please try again.',
            code: 'missing-id-token');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _firebaseAuth.signInWithCredential(credential);
      final user = userCred.user;
      if (user == null) {
        throw Failure('An error occurred. Please try again later.',
            code: 'user-credential-null');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Failure('Google Sign-In failed. Please try again later.', code: e.code);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw Failure('Google Sign-In failed: ${e.code.name}', code: e.code.name);
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _gs.signOut(),
    ]);
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (err) {
      throw Failure('Failed to send reset email. Please try again.', code: err.code);
    }
  }
}
