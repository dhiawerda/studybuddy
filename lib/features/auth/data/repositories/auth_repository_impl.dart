import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

/// Firebase Auth + Firestore `users/{uid}`.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  AppUser _fromAuthUser(User user) => AppUser(
    id: user.uid,
    email: user.email ?? '',
    displayName: user.displayName ?? '',
  );

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) => user == null ? null : _fromAuthUser(user),
  );

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final data = (await _userDoc(user.uid).get()).data();
      if (data == null) return _fromAuthUser(user);
      return AppUserModel.fromMap(user.uid, data).toEntity();
    } on FirebaseException catch (e) {
      throw _firestoreFailure(e);
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _fromAuthUser(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw _authFailure(e);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      user = credential.user!;
    } on FirebaseAuthException catch (e) {
      throw _authFailure(e);
    }

    final profile = AppUserModel(id: user.uid, email: email, displayName: name);
    // Spec F1 § 7: retry the profile write once; if it still fails, sign out
    // so no half-created profile stays signed in.
    try {
      await _writeNewProfile(profile);
    } on FirebaseException {
      try {
        await _writeNewProfile(profile);
      } on FirebaseException {
        await _auth.signOut();
        throw const AuthFailure(
          "We couldn't create your profile. Please try again.",
        );
      }
    }
    return profile.toEntity();
  }

  Future<void> _writeNewProfile(AppUserModel profile) =>
      _userDoc(profile.id)
          .set({...profile.toMap(), 'createdAt': FieldValue.serverTimestamp()});

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _authFailure(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Same answer whether or not the account exists (spec F1 AC9).
      if (e.code == 'user-not-found') return;
      throw _authFailure(e);
    }
  }

  @override
  Future<AppUser> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('You are signed out. Please sign in again.');
    }
    try {
      await _userDoc(user.uid)
          .set({'displayName': name}, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw _firestoreFailure(e);
    }
    return AppUser(id: user.uid, email: user.email ?? '', displayName: name);
  }

  Failure _authFailure(FirebaseAuthException e) => switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-email' ||
    'user-disabled' => const AuthFailure('Wrong email or password'),
    'email-already-in-use' => const AuthFailure('This email is already used'),
    'weak-password' => const AuthFailure('Choose a stronger password'),
    'too-many-requests' => const AuthFailure(
      'Too many attempts. Wait a moment.',
    ),
    'network-request-failed' => const NetworkFailure(
      'No connection. Try again.',
    ),
    _ => const AuthFailure('Something went wrong. Try again.'),
  };

  Failure _firestoreFailure(FirebaseException e) => switch (e.code) {
    'unavailable' ||
    'deadline-exceeded' => const NetworkFailure('No connection. Try again.'),
    'permission-denied' ||
    'unauthenticated' => const AuthFailure('Please sign in again.'),
    'not-found' => const NotFoundFailure('Profile not found.'),
    _ => const NetworkFailure('Something went wrong. Try again.'),
  };
}
