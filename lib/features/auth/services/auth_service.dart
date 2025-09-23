import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:either_dart/either.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:luwas_travel_app/main.dart';

import '../repositories/auth_repository.dart';
import '../repositories/firebase_auth_repository.dart';
import 'package:luwas_travel_app/features/auth/models/failure.dart';

class AuthService {
  late final AuthRepository _authRepository;

  late final FirebaseAuth _auth = FirebaseAuth.instanceFor(app: firebaseApp);
  late final FirebaseFirestore _firestore =
      FirebaseFirestore.instanceFor(app: firebaseApp);

  AuthService() {
    _authRepository = FirebaseAuthRepository(firebaseAuth: _auth);
  }

  // -------------------- Session Validation --------------------
  /// Current signed-in user
  User? get currentUser => _auth.currentUser;

  /// Auth stream with token refresh support
  Stream<User?> authUserStream() => _auth.idTokenChanges();

  /// Check if user is signed in and session valid
  Future<bool> isSignedIn() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.getIdToken(true); // refresh token
      return true;
    } catch (_) {
      return false;
    }
  }

  // -------------------- Error Mapper --------------------
  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already in use.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger one.';
      default:
        return 'Something went wrong. Please try again later.';
    }
  }

  // -------------------- Email/Password Login --------------------
  Future<Either<Failure, User>> logInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _authRepository.logInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await user.getIdToken(true);
      await _ensureUserDoc(user);

      return Right(user);
    } on Failure catch (failure) {
      return Left(failure);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapAuthError(e.code), code: e.code));
    } catch (_) {
      return Left(Failure('Unexpected login error.', code: 'unknown'));
    }
  }

  // -------------------- Email/Password Sign Up --------------------
  Future<Either<Failure, User>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final user = await _authRepository.signUpWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await user.getIdToken(true);
      await _ensureUserDoc(user, name: name);

      return Right(user);
    } on Failure catch (failure) {
      return Left(failure);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapAuthError(e.code), code: e.code));
    } catch (_) {
      return Left(Failure('Unexpected sign-up error.', code: 'unknown'));
    }
  }

  // -------------------- Google Sign-In --------------------
  Future<Either<Failure, User?>> signInWithGoogle() async {
    try {
      final user = await _authRepository.signInWithGoogle();
      if (user != null) {
        await user.getIdToken(true);
        await _ensureUserDoc(user);
      }
      return Right(user);
    } on Failure catch (failure) {
      return Left(failure);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapAuthError(e.code), code: e.code));
    } catch (_) {
      return Left(Failure('Unexpected Google sign-in error.', code: 'unknown'));
    }
  }

  /// Link Google to an existing email/password account
  Future<Either<Failure, void>> linkGoogleAccount(User user) async {
    try {
      final googleUser = await _authRepository.signInWithGoogle();
      if (googleUser != null) {
        final credential = GoogleAuthProvider.credential(
          idToken: await googleUser.getIdToken(),
        );
        await user.linkWithCredential(credential);
      }
      return const Right(null);
    } catch (e) {
      return Left(Failure('Failed to link Google account.', code: 'link-failed'));
    }
  }

  // -------------------- Sign Out --------------------
  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  // -------------------- Reset Password --------------------
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _authRepository.resetPassword(email.trim());
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (_) {
      return Left(Failure('Failed to send reset email.', code: 'reset-failed'));
    }
  }

  // -------------------- Delete Account --------------------
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return const Right(null);
    } catch (_) {
      return Left(Failure('Failed to delete account.', code: 'delete-failed'));
    }
  }

  // -------------------- Email Verification --------------------
  Future<bool> isEmailVerified() async {
    final user = _auth.currentUser;
    await user?.reload();
    return user?.emailVerified ?? false;
  }

  // -------------------- Firestore User Document --------------------
  Future<void> _ensureUserDoc(User user, {String? name}) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();

    final metadata = {
      'lastLoginAt': FieldValue.serverTimestamp(),
      'signInMethod': user.providerData.isNotEmpty
          ? user.providerData.first.providerId
          : 'password',
    };

    if (!snap.exists) {
      await docRef.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'name': name ?? user.displayName ?? '',
        'role': 'user',
        'bookings': [],
        'preferences': {},
        'photoUrl': user.photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        ...metadata,
      });
    } else {
      await docRef.set(
        {
          'updatedAt': FieldValue.serverTimestamp(),
          ...metadata,
        },
        SetOptions(merge: true),
      );
    }
  }
}
