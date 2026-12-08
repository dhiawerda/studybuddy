import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

/// Firebase Auth error codes → the messages of spec F1 (AC2, AC5, § 7).
/// Firestore is never reached in these tests.
void main() {
  late MockFirebaseAuth auth;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = MockFirebaseAuth();
    repository = AuthRepositoryImpl(auth, MockFirebaseFirestore());
  });

  FirebaseAuthException error(String code) => FirebaseAuthException(code: code);

  Matcher failure<T extends Failure>(String message) =>
      throwsA(isA<T>().having((f) => f.message, 'message', message));

  void signInThrows(String code) => when(
    () => auth.signInWithEmailAndPassword(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenThrow(error(code));

  void registerThrows(String code) => when(
    () => auth.createUserWithEmailAndPassword(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenThrow(error(code));

  group('signIn', () {
    test('returns the signed-in user', () async {
      final user = MockUser();
      when(() => user.uid).thenReturn('uid-1');
      when(() => user.email).thenReturn('ada@uni.edu');
      when(() => user.displayName).thenReturn(null);
      final credential = MockUserCredential();
      when(() => credential.user).thenReturn(user);
      when(
        () => auth.signInWithEmailAndPassword(
          email: 'ada@uni.edu',
          password: 'secret123',
        ),
      ).thenAnswer((_) async => credential);

      expect(
        await repository.signIn(email: 'ada@uni.edu', password: 'secret123'),
        const AppUser(id: 'uid-1', email: 'ada@uni.edu', displayName: ''),
      );
    });

    test(
      'wrong credentials → "Wrong email or password", never which (AC5)',
      () {
        for (final code in [
          'invalid-credential',
          'wrong-password',
          'user-not-found',
          'invalid-email',
          'user-disabled',
        ]) {
          signInThrows(code);
          expect(
            () => repository.signIn(email: 'a@b.co', password: 'x'),
            failure<AuthFailure>('Wrong email or password'),
            reason: code,
          );
        }
      },
    );

    test('too-many-requests → "Too many attempts. Wait a moment."', () {
      signInThrows('too-many-requests');
      expect(
        () => repository.signIn(email: 'a@b.co', password: 'x'),
        failure<AuthFailure>('Too many attempts. Wait a moment.'),
      );
    });

    test('network-request-failed → NetworkFailure "No connection"', () {
      signInThrows('network-request-failed');
      expect(
        () => repository.signIn(email: 'a@b.co', password: 'x'),
        failure<NetworkFailure>('No connection. Try again.'),
      );
    });

    test('an unknown code → generic AuthFailure', () {
      signInThrows('internal-error');
      expect(
        () => repository.signIn(email: 'a@b.co', password: 'x'),
        failure<AuthFailure>('Something went wrong. Try again.'),
      );
    });
  });

  group('register', () {
    Future<void> register() =>
        repository.register(name: 'Ada', email: 'a@b.co', password: 'x');

    test('email-already-in-use → "This email is already used" (AC2)', () {
      registerThrows('email-already-in-use');
      expect(register, failure<AuthFailure>('This email is already used'));
    });

    test('weak-password → "Choose a stronger password"', () {
      registerThrows('weak-password');
      expect(register, failure<AuthFailure>('Choose a stronger password'));
    });
  });

  group('sendPasswordReset', () {
    void resetThrows(String code) =>
        when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
            .thenThrow(error(code));

    test(
      'user-not-found completes normally: same answer either way (AC9)',
      () async {
        resetThrows('user-not-found');
        await expectLater(repository.sendPasswordReset('a@b.co'), completes);
      },
    );

    test('network-request-failed → NetworkFailure', () {
      resetThrows('network-request-failed');
      expect(
        () => repository.sendPasswordReset('a@b.co'),
        failure<NetworkFailure>('No connection. Try again.'),
      );
    });
  });
}
