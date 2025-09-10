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
    } on FirebaseException catch (e) {
      return Left(Failure(
        'Couldn’t load your profile (${e.code}). Please try again.',
        code: e.code,
      ));
    } catch (_) {
      return Left(Failure('Unexpected error. Please try again.', code: 'unknown'));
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
    } on FirebaseException catch (e) {
      return Left(Failure(
        'Couldn’t finish setting up your profile (${e.code}).',
        code: e.code,
      ));
    } catch (_) {
      return Left(Failure('Unexpected error during sign up.', code: 'unknown'));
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
    } on FirebaseException catch (e) {
      return Left(Failure(
        'Couldn’t finish Google sign-in (${e.code}).',
        code: e.code,
      ));
    } catch (_) {
      return Left(Failure('Unexpected error with Google Sign-In.', code: 'unknown'));
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _authRepository.resetPassword(email.trim());
      return const Right(null);
    } on Failure catch (failure) {
      return Left(failure);
    } catch (e) {
      return Left(Failure('Failed to send reset email.', code: 'reset-failed'));
    }
  }

  // -------------------- Firestore user doc bootstrap --------------------
  Future<void> _ensureUserDoc(User user, {String? name}) async {
    final docRef = _firestore.collection('users').doc(user.uid);

    // Regular get() (cache+server) avoids long stalls if the network is slow.
    final snap = await docRef.get();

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
      });
    } else {
      await docRef.set(
        {'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    }
  }
}
