import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/core/error/firestore_failure.dart';

void main() {
  FirebaseException error(String code) =>
      FirebaseException(plugin: 'cloud_firestore', code: code);

  group('firestoreFailure', () {
    test(
      'unavailable and deadline-exceeded → NetworkFailure "No connection"',
      () {
        for (final code in ['unavailable', 'deadline-exceeded']) {
          expect(
            firestoreFailure(error(code)),
            isA<NetworkFailure>().having(
              (f) => f.message,
              'message',
              'No connection. Try again.',
            ),
          );
        }
      },
    );

    test('permission-denied and unauthenticated → AuthFailure', () {
      for (final code in ['permission-denied', 'unauthenticated']) {
        expect(
          firestoreFailure(error(code)),
          isA<AuthFailure>().having(
            (f) => f.message,
            'message',
            'Please sign in again.',
          ),
        );
      }
    });

    test('not-found → NotFoundFailure with the given message', () {
      expect(
        firestoreFailure(error('not-found'), notFound: 'This note was deleted'),
        isA<NotFoundFailure>().having(
          (f) => f.message,
          'message',
          'This note was deleted',
        ),
      );
    });

    test('any other code → generic NetworkFailure', () {
      expect(
        firestoreFailure(error('internal')),
        isA<NetworkFailure>().having(
          (f) => f.message,
          'message',
          'Something went wrong. Try again.',
        ),
      );
    });
  });

  group('withFailures', () {
    test('turns a FirebaseException in the stream into a Failure', () {
      expect(
        withFailures(Stream<int>.error(error('unavailable'))),
        emitsError(isA<NetworkFailure>()),
      );
    });

    test('passes data and other errors through', () {
      expect(withFailures(Stream.value(1)), emits(1));
      expect(
        withFailures(Stream<int>.error(const AiFailure('x'))),
        emitsError(isA<AiFailure>()),
      );
    });
  });
}
